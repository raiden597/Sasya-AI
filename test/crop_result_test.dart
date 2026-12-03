import 'package:flutter_test/flutter_test.dart';
import 'package:sasya_ai/models/crop_result.dart';

CropAnalysisResult parse(String healthy) => CropAnalysisResult.fromAIResponse(
      'CROP: Tomato\nDISEASE: Healthy\nHEALTHY: $healthy\nSEVERITY: None\n'
      'CONFIDENCE: 90%\nSYMPTOMS: none\nTREATMENT: a | b\nPREVENTION: c\n'
      'PESTICIDE: none',
    );

void main() {
  test('English yes/no', () {
    expect(parse('yes').isHealthy, isTrue);
    expect(parse('Yes').isHealthy, isTrue);
    expect(parse('no').isHealthy, isFalse);
  });

  test('native-language "yes" is recognised as healthy', () {
    for (final yes in ['हाँ', 'होय', 'ஆம்', 'అవును', 'হ্যাঁ', 'ಹೌದು', 'ਹਾਂ']) {
      expect(parse(yes).isHealthy, isTrue, reason: yes);
    }
  });

  test('native-language "no" stays unhealthy', () {
    for (final no in ['नहीं', 'नाही', 'இல்லை', 'కాదు', 'না', 'ಇಲ್ಲ', 'ਨਹੀਂ']) {
      expect(parse(no).isHealthy, isFalse, reason: no);
    }
  });

  test('list fields split on |', () {
    final r = parse('no');
    expect(r.treatment, ['a', 'b']);
    expect(r.prevention, ['c']);
  });
}
