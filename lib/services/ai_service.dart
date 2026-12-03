import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart'
    show compute, debugPrint, visibleForTesting;
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import '../models/crop_result.dart';
import 'key_service.dart';
import 'model_provider.dart';

// Top-level so compute() can send it to an isolate
String _compressAndEncode(Uint8List bytes) {
  final image = img.decodeImage(bytes);
  if (image == null) throw Exception('Could not decode image');
  img.Image resized = image;
  const maxDim = 512;
  if (image.width > maxDim || image.height > maxDim) {
    final scale =
        maxDim / (image.width > image.height ? image.width : image.height);
    resized = img.copyResize(
      image,
      width: (image.width * scale).round(),
      height: (image.height * scale).round(),
    );
  }
  return base64Encode(Uint8List.fromList(img.encodeJpg(resized, quality: 70)));
}

/// Thrown when the AI provider rejects the request for rate/quota reasons
/// (HTTP 429). Callers should ask the user to wait, not fall back to fake data.
class AiRateLimitException implements Exception {
  @override
  String toString() => 'AiRateLimitException';
}

/// Any other non-200 reply from the AI provider. The raw body is kept for
/// debugging but should not be shown to users.
class AiHttpException implements Exception {
  final int statusCode;
  final String body;
  const AiHttpException(this.statusCode, this.body);

  @override
  String toString() => 'AiHttpException($statusCode): $body';
}

/// The outcome of a scan: the diagnosis, plus which tier produced it when
/// that wasn't the user's selected tier (null when no fallback happened).
class AiScan {
  final CropAnalysisResult result;
  final AiModel? fallbackTier;
  const AiScan(this.result, {this.fallbackTier});
}

/// A failure caused by the specific model (removed, rejected the request,
/// provider down, empty answer) rather than by the key, credits or network —
/// worth retrying on the other model tier.
class _ModelFailure implements Exception {
  final Object cause;

  /// True when the same request to this model will keep failing (model
  /// removed or request rejected), so it is skipped for the rest of the
  /// session instead of costing a wasted call on every scan.
  final bool permanent;
  const _ModelFailure(this.cause, {required this.permanent});
}

class AIService {
  AIService({http.Client? client}) : _client = client;

  /// Injected in tests; null means the default `http` client.
  final http.Client? _client;

  static String get _apiKey => KeyService.currentKey ?? '';

  static const String _baseUrl = 'https://openrouter.ai/api/v1/chat/completions';

  static bool isApiKeyMissing() => !KeyService.hasKey;

  /// Output-token budget per scan. Indic scripts use several tokens per word,
  /// so this leaves room for a full 9-field answer in any supported language.
  /// If the account can't afford it, OpenRouter replies 402 with the exact
  /// affordable amount and we retry once with that (see _analyzeWith).
  static const int _maxTokens = 800;

  /// Model slugs that failed permanently this session (see _ModelFailure).
  static final Set<String> _unavailableSlugs = {};

  @visibleForTesting
  static void resetUnavailableModels() => _unavailableSlugs.clear();

  /// HTTP statuses that point at the model itself rather than the key (401),
  /// credits (402), moderation (403) or rate limits (429):
  /// 400 = request rejected by this model (e.g. unsupported parameter),
  /// 404 = model removed / no endpoint supports image input,
  /// 408/5xx = that model's provider timed out or is down.
  static const Set<int> _modelSpecificStatuses = {400, 404, 408, 500, 502, 503, 504};

  /// The selected model first, then the other tier(s). Models already known
  /// to be unavailable go last — still tried if nothing else works, in case
  /// they've come back.
  static List<AiModel> _modelOrder(AiModel selected) {
    final all = [
      selected,
      for (final m in AiModel.values)
        if (m != selected) m,
    ];
    return [
      ...all.where((m) => !_unavailableSlugs.contains(m.slug)),
      ...all.where((m) => _unavailableSlugs.contains(m.slug)),
    ];
  }

  Future<http.Response> _postToAI(
      String model, String base64Image, String prompt, int maxTokens) {
    final post = _client?.post ?? http.post;
    return post(
      Uri.parse(_baseUrl),
      headers: {
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'model': model,
        'max_tokens': maxTokens,
        // Disable hidden "thinking" tokens. Gemini 3.x flash is a reasoning
        // model; left on, it spends the whole max_tokens budget thinking and
        // returns empty content. We only need a short structured answer.
        'reasoning': {'enabled': false},
        'messages': [
          {
            'role': 'user',
            'content': [
              {'type': 'text', 'text': prompt},
              {
                'type': 'image_url',
                'image_url': {'url': 'data:image/jpeg;base64,$base64Image'},
              },
            ],
          }
        ],
      }),
    ).timeout(const Duration(seconds: 30));
  }

  Future<AiScan> analyzeCropBytes(Uint8List bytes, String language) async {
    // Run in isolate — avoids blocking the UI thread on low-end devices
    final base64Image = await compute(_compressAndEncode, bytes);
    final prompt = _buildPrompt(language);

    // Try the selected model, falling back to the other tier only for
    // model-specific failures. Key, credit, rate-limit and network errors
    // propagate immediately — another model wouldn't fix them.
    Object? lastFailure;
    final selected = aiModel.value;
    for (final model in _modelOrder(selected)) {
      try {
        final result = await _analyzeWith(model.slug, base64Image, prompt);
        return AiScan(result, fallbackTier: model == selected ? null : model);
      } on _ModelFailure catch (f) {
        debugPrint('Model ${model.slug} failed (${f.cause}); trying fallback');
        if (f.permanent) _unavailableSlugs.add(model.slug);
        lastFailure = f.cause;
      }
    }
    throw lastFailure!;
  }

  Future<CropAnalysisResult> _analyzeWith(
      String model, String base64Image, String prompt) async {
    var response = await _postToAI(model, base64Image, prompt, _maxTokens);

    // On 402: extract exact affordable amount and retry once inline
    if (response.statusCode == 402) {
      String errorMsg = '';
      try {
        errorMsg =
            (jsonDecode(response.body)['error']?['message'] as String?) ?? '';
      } catch (_) {
        errorMsg = '';
      }
      final m = RegExp(r'can only afford (\d+)').firstMatch(errorMsg);
      if (m != null) {
        final affordable = (int.parse(m.group(1)!) - 2).clamp(10, _maxTokens);
        response = await _postToAI(model, base64Image, prompt, affordable);
      }
    }

    final status = response.statusCode;
    if (status == 429) throw AiRateLimitException();
    if (_modelSpecificStatuses.contains(status)) {
      throw _ModelFailure(
        AiHttpException(status, response.body),
        permanent: status == 400 || status == 404,
      );
    }
    if (status != 200) throw AiHttpException(status, response.body);

    final Map<String, dynamic> body;
    try {
      body = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw _ModelFailure(
        Exception('Invalid response from server. Please try again.'),
        permanent: false,
      );
    }
    final text = body['choices']?[0]?['message']?['content'] as String? ?? '';
    // Empty content usually means the model spent the budget on hidden
    // reasoning — another model may well answer.
    if (text.isEmpty) {
      throw _ModelFailure(Exception('Empty response from AI'), permanent: false);
    }

    return CropAnalysisResult.fromAIResponse(text);
  }

  static bool isImageTooBlurry(Uint8List bytes) {
    try {
      final image = img.decodeImage(bytes);
      if (image == null) return false;
      final small = img.copyResize(img.grayscale(image), width: 200);
      double laplacianVariance = 0;
      int count = 0;
      for (int y = 1; y < small.height - 1; y++) {
        for (int x = 1; x < small.width - 1; x++) {
          final c = small.getPixel(x, y).r.toDouble();
          final t = small.getPixel(x, y - 1).r.toDouble();
          final b = small.getPixel(x, y + 1).r.toDouble();
          final l = small.getPixel(x - 1, y).r.toDouble();
          final r = small.getPixel(x + 1, y).r.toDouble();
          final lap = (4 * c - t - b - l - r).abs();
          laplacianVariance += lap * lap;
          count++;
        }
      }
      return count > 0 && (laplacianVariance / count) < 80;
    } catch (_) {
      return false;
    }
  }

  static const Map<String, String> _languageNames = {
    'en': 'English',
    'hi': 'Hindi',
    'mr': 'Marathi',
    'ta': 'Tamil',
    'te': 'Telugu',
    'bn': 'Bengali',
    'kn': 'Kannada',
    'pa': 'Punjabi',
  };

  String _buildPrompt(String language) {
    final langName = _languageNames[language] ?? 'English';
    return '''Analyze this crop/plant image as an Indian agricultural expert. Respond in EXACTLY this format. Keep each field brief (one short phrase or sentence). Separate list items with |. Keep the field labels in English. Write all values in $langName, except HEALTHY and SEVERITY which must always be in English:

CROP: [crop name]
DISEASE: [disease name or "Healthy"]
HEALTHY: [always English: yes/no]
SEVERITY: [always English: Low/Medium/High/None]
CONFIDENCE: [e.g. 85%]
SYMPTOMS: [key symptom, brief]
TREATMENT: [action 1 | action 2]
PREVENTION: [tip 1 | tip 2]
PESTICIDE: [product name and dose]''';
  }

  CropAnalysisResult getDemoResult(String language) {
    if (language == 'hi') {
      return CropAnalysisResult(
        cropName: 'टमाटर',
        diseaseName: 'पत्ती झुलसा रोग',
        isHealthy: false,
        severity: 'मध्यम',
        confidence: '87%',
        symptoms: 'पत्तियों पर भूरे धब्बे और पीले किनारे, फफूंद संक्रमण का संकेत',
        treatment: [
          'संक्रमित पत्तियों को तुरंत हटाएं',
          'कॉपर ऑक्सीक्लोराइड स्प्रे करें (2g/L)',
          'सप्ताह में 2 बार सुबह सिंचाई करें',
        ],
        prevention: [
          'पौधों के बीच उचित दूरी रखें',
          'पत्तियों पर पानी लगने से बचें',
        ],
        pesticide: 'Mancozeb 75% WP (Indofil M-45) - 2 ग्राम प्रति लीटर पानी',
      );
    }
    return CropAnalysisResult(
      cropName: 'Tomato',
      diseaseName: 'Early Blight',
      isHealthy: false,
      severity: 'Medium',
      confidence: '87%',
      symptoms: 'Brown spots with yellow halos on leaves, indicating fungal infection',
      treatment: [
        'Remove infected leaves immediately',
        'Spray Copper Oxychloride (2g/L water)',
        'Water at base of plant, not on leaves',
      ],
      prevention: [
        'Maintain proper spacing between plants',
        'Avoid overhead watering',
      ],
      pesticide: 'Mancozeb 75% WP (Indofil M-45) - 2g per litre of water',
    );
  }
}
