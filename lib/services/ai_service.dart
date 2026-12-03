import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show compute;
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

class AIService {
  static String get _apiKey => KeyService.currentKey ?? '';

  /// The user-selected model (defaults to the economy tier).
  static String get _model => aiModel.value.slug;
  static const String _baseUrl = 'https://openrouter.ai/api/v1/chat/completions';

  static bool isApiKeyMissing() => !KeyService.hasKey;

  /// Output-token budget per scan. Indic scripts use several tokens per word,
  /// so this leaves room for a full 9-field answer in any supported language.
  /// If the account can't afford it, OpenRouter replies 402 with the exact
  /// affordable amount and we retry once with that (see analyzeCropBytes).
  static const int _maxTokens = 800;

  Future<http.Response> _postToAI(String base64Image, String prompt, int maxTokens) {
    return http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'model': _model,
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

  Future<CropAnalysisResult> analyzeCropBytes(Uint8List bytes, String language) async {
    // Run in isolate — avoids blocking the UI thread on low-end devices
    final base64Image = await compute(_compressAndEncode, bytes);
    final prompt = _buildPrompt(language);

    var response = await _postToAI(base64Image, prompt, _maxTokens);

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
        response = await _postToAI(base64Image, prompt, affordable);
      }
    }

    if (response.statusCode == 429) throw AiRateLimitException();
    if (response.statusCode != 200) {
      throw AiHttpException(response.statusCode, response.body);
    }

    final Map<String, dynamic> body;
    try {
      body = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw Exception('Invalid response from server. Please try again.');
    }
    final text = body['choices']?[0]?['message']?['content'] as String? ?? '';
    if (text.isEmpty) throw Exception('Empty response from AI');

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
