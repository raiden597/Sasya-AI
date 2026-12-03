import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image/image.dart' as img;
import 'package:sasya_ai/services/ai_service.dart';
import 'package:sasya_ai/services/key_service.dart';
import 'package:sasya_ai/services/model_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _okAnswer = 'CROP: Tomato\nDISEASE: Early Blight\nHEALTHY: no\n'
    'SEVERITY: Medium\nCONFIDENCE: 80%\nSYMPTOMS: spots\n'
    'TREATMENT: a | b\nPREVENTION: c\nPESTICIDE: Mancozeb 2g/L';

http.Response _ok([String content = _okAnswer]) => http.Response(
      jsonEncode({
        'choices': [
          {
            'message': {'content': content}
          }
        ]
      }),
      200,
    );

http.Response _err(int status, String message) => http.Response(
      jsonEncode({
        'error': {'code': status, 'message': message}
      }),
      status,
    );

final _accurate = AiModel.accurate.slug;
final _economy = AiModel.economy.slug;

/// Fake OpenRouter: answers per model slug and records the order of calls.
({MockClient client, List<String> calls}) _server(
    Map<String, http.Response Function()> byModel) {
  final calls = <String>[];
  final client = MockClient((req) async {
    final model = (jsonDecode(req.body) as Map)['model'] as String;
    calls.add(model);
    return byModel[model]!();
  });
  return (client: client, calls: calls);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Uint8List photo;

  setUpAll(() {
    photo = Uint8List.fromList(img.encodeJpg(img.Image(width: 64, height: 64)));
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await KeyService.saveKey('sk-or-test');
    AIService.resetUnavailableModels();
    aiModel.value = AiModel.accurate;
  });

  test('uses the selected model when it works', () async {
    final s = _server({_accurate: () => _ok()});
    final r = await AIService(client: s.client).analyzeCropBytes(photo, 'en');
    expect(r.result.cropName, 'Tomato');
    expect(r.fallbackTier, isNull);
    expect(s.calls, [_accurate]);
  });

  test('accurate slug is Gemini 3.8 Flash', () {
    expect(_accurate, 'google/gemini-3.8-flash');
  });

  test('removed model (404) falls back and is skipped next time', () async {
    final s = _server({
      _accurate: () => _err(404, 'No endpoints found for this model'),
      _economy: () => _ok(),
    });
    final ai = AIService(client: s.client);

    final r = await ai.analyzeCropBytes(photo, 'en');
    expect(r.result.diseaseName, 'Early Blight');
    expect(r.fallbackTier, AiModel.economy);
    expect(s.calls, [_accurate, _economy]);

    // Second scan goes straight to the working model — no wasted call.
    s.calls.clear();
    await ai.analyzeCropBytes(photo, 'en');
    expect(s.calls, [_economy]);
  });

  test('rejected request (400, e.g. reasoning cannot be disabled) falls back',
      () async {
    final s = _server({
      _accurate: () => _err(400, 'Reasoning is mandatory for this endpoint'),
      _economy: () => _ok(),
    });
    await AIService(client: s.client).analyzeCropBytes(photo, 'en');
    expect(s.calls, [_accurate, _economy]);
  });

  test('provider outage (503) falls back but is retried on the next scan',
      () async {
    final s = _server({
      _accurate: () => _err(503, 'Provider unavailable'),
      _economy: () => _ok(),
    });
    final ai = AIService(client: s.client);
    await ai.analyzeCropBytes(photo, 'en');
    s.calls.clear();
    await ai.analyzeCropBytes(photo, 'en');
    expect(s.calls, [_accurate, _economy]); // transient: not remembered
  });

  test('empty answer falls back', () async {
    final s = _server({
      _accurate: () => _ok(''),
      _economy: () => _ok(),
    });
    await AIService(client: s.client).analyzeCropBytes(photo, 'en');
    expect(s.calls, [_accurate, _economy]);
  });

  test('economy selected falls back to accurate', () async {
    aiModel.value = AiModel.economy;
    final s = _server({
      _economy: () => _err(404, 'not found'),
      _accurate: () => _ok(),
    });
    final r = await AIService(client: s.client).analyzeCropBytes(photo, 'en');
    expect(r.fallbackTier, AiModel.accurate);
    expect(s.calls, [_economy, _accurate]);
  });

  test('bad key (401) does not fall back', () async {
    final s = _server({_accurate: () => _err(401, 'User not found')});
    await expectLater(
      AIService(client: s.client).analyzeCropBytes(photo, 'en'),
      throwsA(isA<AiHttpException>()
          .having((e) => e.statusCode, 'statusCode', 401)),
    );
    expect(s.calls, [_accurate]);
  });

  test('rate limit (429) does not fall back', () async {
    final s = _server({_accurate: () => _err(429, 'Rate limit exceeded')});
    await expectLater(
      AIService(client: s.client).analyzeCropBytes(photo, 'en'),
      throwsA(isA<AiRateLimitException>()),
    );
    expect(s.calls, [_accurate]);
  });

  test('both models failing surfaces the last error', () async {
    final s = _server({
      _accurate: () => _err(404, 'gone'),
      _economy: () => _err(503, 'down'),
    });
    await expectLater(
      AIService(client: s.client).analyzeCropBytes(photo, 'en'),
      throwsA(isA<AiHttpException>()
          .having((e) => e.statusCode, 'statusCode', 503)),
    );
    expect(s.calls, [_accurate, _economy]);
  });
}
