import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sasya_ai/models/crop_result.dart';
import 'package:sasya_ai/screens/result_screen.dart';
import 'package:sasya_ai/services/model_provider.dart';

final _result = CropAnalysisResult(
  cropName: 'Tomato',
  diseaseName: 'Early Blight',
  isHealthy: false,
  severity: 'Medium',
  confidence: '80%',
  symptoms: 'spots',
  treatment: ['a'],
  prevention: ['b'],
  pesticide: 'Mancozeb 2g/L',
);

Widget _screen({AiModel? fallbackTier, String lang = 'en'}) => MaterialApp(
      home: ResultScreen(
        result: _result,
        imageBytes: Uint8List(0),
        lang: lang,
        skipSave: true,
        fallbackTier: fallbackTier,
      ),
    );

void main() {
  testWidgets('no notice when the selected model answered', (tester) async {
    await tester.pumpWidget(_screen());
    expect(find.textContaining("wasn't available"), findsNothing);
  });

  testWidgets('notice when it fell back to Economy', (tester) async {
    await tester.pumpWidget(_screen(fallbackTier: AiModel.economy));
    expect(find.textContaining('higher-accuracy AI model wasn\'t available'),
        findsOneWidget);
  });

  testWidgets('notice when it fell back to Accurate', (tester) async {
    await tester.pumpWidget(_screen(fallbackTier: AiModel.accurate));
    expect(find.textContaining('credit-saving AI model wasn\'t available'),
        findsOneWidget);
  });

  testWidgets('notice is localized', (tester) async {
    await tester.pumpWidget(_screen(fallbackTier: AiModel.economy, lang: 'hi'));
    expect(find.textContaining('अधिक सटीकता वाला AI मॉडल'), findsOneWidget);
  });
}
