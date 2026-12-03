import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sasya_ai/models/crop_result.dart';
import 'package:sasya_ai/services/history_service.dart';

class _FakePathProvider extends PathProviderPlatform {
  _FakePathProvider(this.path);
  final String path;

  @override
  Future<String?> getApplicationDocumentsPath() async => path;
}

CropAnalysisResult _result(String crop) => CropAnalysisResult(
      cropName: crop,
      diseaseName: 'Early Blight',
      isHealthy: false,
      severity: 'Medium',
      confidence: '90%',
      symptoms: 'spots',
      treatment: ['remove leaves'],
      prevention: ['spacing'],
      pesticide: 'Mancozeb',
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late HistoryService service;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('history_test');
    PathProviderPlatform.instance = _FakePathProvider(tempDir.path);
    SharedPreferences.setMockInitialValues({});
    service = HistoryService();
  });

  tearDown(() {
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  test('save writes image to file, not into prefs JSON', () async {
    final bytes = Uint8List.fromList(List.generate(64, (i) => i));
    await service.save(bytes, _result('Tomato'), 'en');

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('scan_history')!;
    expect(raw.contains('"image"'), isFalse,
        reason: 'image bytes must not be serialized into prefs');

    final entries = await service.loadAll();
    expect(entries, hasLength(1));
    expect(entries.first.imageBytes, bytes);

    final files = tempDir
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.jpg'));
    expect(files, hasLength(1));
  });

  test('legacy base64 entries are migrated to files on first load', () async {
    final bytes = Uint8List.fromList([1, 2, 3, 4, 5]);
    final legacyJson = jsonEncode([
      {
        'id': '111',
        'timestamp': DateTime(2026, 1, 1).toIso8601String(),
        'image': base64Encode(bytes), // old storage format
        'lang': 'hi',
        'pinned': true,
        'cropName': 'Rice',
        'diseaseName': 'Blast',
        'isHealthy': false,
        'severity': 'High',
        'confidence': '80%',
        'symptoms': 's',
        'treatment': ['t'],
        'prevention': ['p'],
        'pesticide': 'x',
      }
    ]);
    SharedPreferences.setMockInitialValues({'scan_history': legacyJson});

    final entries = await service.loadAll();
    expect(entries, hasLength(1));
    expect(entries.first.imageBytes, bytes);
    expect(entries.first.pinned, isTrue);

    // Migration: prefs rewritten without base64, image now on disk.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('scan_history')!.contains('"image"'), isFalse);
    expect(File('${tempDir.path}/history_images/111.jpg').existsSync(), isTrue);

    // Second load reads from the file path.
    final again = await service.loadAll();
    expect(again.first.imageBytes, bytes);
  });

  test('trim over cap deletes the dropped image files', () async {
    for (var i = 0; i < 32; i++) {
      await service.save(
          Uint8List.fromList([i]), _result('Crop$i'), 'en');
      // ids come from millisecondsSinceEpoch — keep them unique
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
    final entries = await service.loadAll();
    expect(entries, hasLength(30));

    final files = Directory('${tempDir.path}/history_images')
        .listSync()
        .whereType<File>();
    expect(files, hasLength(30), reason: 'trimmed images must be deleted');
  });

  test('delete removes entry and its image file', () async {
    await service.save(Uint8List.fromList([9]), _result('Onion'), 'en');
    final id = (await service.loadAll()).first.id;

    await service.delete(id);
    expect(await service.loadAll(), isEmpty);
    expect(File('${tempDir.path}/history_images/$id.jpg').existsSync(), isFalse);
  });

  test('clearAll wipes prefs and image directory', () async {
    await service.save(Uint8List.fromList([9]), _result('Onion'), 'en');
    await service.clearAll();
    expect(await service.loadAll(), isEmpty);
    expect(Directory('${tempDir.path}/history_images').existsSync(), isFalse);
  });

  test('entry with missing image file is skipped, others survive', () async {
    await service.save(Uint8List.fromList([1]), _result('A'), 'en');
    await Future<void>.delayed(const Duration(milliseconds: 2));
    await service.save(Uint8List.fromList([2]), _result('B'), 'en');

    final entries = await service.loadAll();
    final victim = entries.last.id;
    File('${tempDir.path}/history_images/$victim.jpg').deleteSync();

    final reloaded = await service.loadAll();
    expect(reloaded, hasLength(1));
    expect(reloaded.first.id, isNot(victim));
  });
}
