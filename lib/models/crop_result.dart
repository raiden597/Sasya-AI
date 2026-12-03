class CropAnalysisResult {
  final String cropName;
  final String diseaseName;
  final bool isHealthy;
  final String severity;
  final String confidence;
  final String symptoms;
  final List<String> treatment;
  final List<String> prevention;
  final String pesticide;

  CropAnalysisResult({
    required this.cropName,
    required this.diseaseName,
    required this.isHealthy,
    required this.severity,
    required this.confidence,
    required this.symptoms,
    required this.treatment,
    required this.prevention,
    required this.pesticide,
  });

  // Parse the tagged format from AI response
  factory CropAnalysisResult.fromAIResponse(String response) {
    String getField(String tag) {
      final regex = RegExp('$tag\\s*:\\s*(.+)', caseSensitive: false);
      final match = regex.firstMatch(response);
      return match?.group(1)?.trim().replaceAll(RegExp(r'^\[|\]$'), '').trim() ?? '';
    }

    List<String> getList(String fieldValue) {
      return fieldValue
          .split('|')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }

    // The prompt asks for English yes/no; the native-language "yes" words are a
    // fallback in case the model translates the value anyway.
    const nativeYes = [
      'हाँ', 'हां', 'होय', 'ஆம்', 'అవును', 'হ্যাঁ', 'ಹೌದು', 'ਹਾਂ', 'स्वस्थ',
    ];
    final healthy = getField('HEALTHY').toLowerCase();
    final isHealthy = healthy.startsWith('y') ||
        healthy.startsWith('true') ||
        nativeYes.any(healthy.startsWith);

    return CropAnalysisResult(
      cropName: getField('CROP').isEmpty ? 'Unknown plant' : getField('CROP'),
      diseaseName: getField('DISEASE').isEmpty ? 'Unknown' : getField('DISEASE'),
      isHealthy: isHealthy,
      severity: getField('SEVERITY').isEmpty ? 'Unknown' : getField('SEVERITY'),
      confidence: getField('CONFIDENCE').isEmpty ? 'N/A' : getField('CONFIDENCE'),
      symptoms: getField('SYMPTOMS'),
      treatment: getList(getField('TREATMENT')),
      prevention: getList(getField('PREVENTION')),
      pesticide: getField('PESTICIDE'),
    );
  }
}
