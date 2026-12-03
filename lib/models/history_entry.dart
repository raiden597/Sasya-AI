import 'dart:typed_data';
import 'crop_result.dart';

class HistoryEntry {
  final String id;
  final DateTime timestamp;
  final Uint8List imageBytes;
  final CropAnalysisResult result;
  final String lang;
  bool pinned;

  HistoryEntry({
    required this.id,
    required this.timestamp,
    required this.imageBytes,
    required this.result,
    required this.lang,
    this.pinned = false,
  });

  // Image bytes are NOT serialized here — HistoryService stores them as a
  // file named <id>.jpg. Keeping megabytes of base64 out of SharedPreferences
  // avoids slow startup and Android's binder transaction limit.
  Map<String, dynamic> toJson() => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'lang': lang,
        'pinned': pinned,
        'cropName': result.cropName,
        'diseaseName': result.diseaseName,
        'isHealthy': result.isHealthy,
        'severity': result.severity,
        'confidence': result.confidence,
        'symptoms': result.symptoms,
        'treatment': result.treatment,
        'prevention': result.prevention,
        'pesticide': result.pesticide,
      };

  factory HistoryEntry.fromJson(Map<String, dynamic> json,
      {required Uint8List imageBytes}) {
    return HistoryEntry(
      id: json['id'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString(),
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
      imageBytes: imageBytes,
      lang: json['lang'] ?? 'en',
      pinned: json['pinned'] as bool? ?? false,
      result: CropAnalysisResult(
        cropName: json['cropName'] ?? '',
        diseaseName: json['diseaseName'] ?? '',
        isHealthy: json['isHealthy'] ?? false,
        severity: json['severity'] ?? '',
        confidence: json['confidence'] ?? '',
        symptoms: json['symptoms'] ?? '',
        treatment: List<String>.from(json['treatment'] ?? []),
        prevention: List<String>.from(json['prevention'] ?? []),
        pesticide: json['pesticide'] ?? '',
      ),
    );
  }
}
