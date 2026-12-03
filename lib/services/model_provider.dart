import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// AI model tiers the user can choose between for crop analysis.
enum AiModel {
  /// Higher accuracy — Gemini 3.8 Flash. (Was Gemini 2.5 Flash until it was
  /// removed from OpenRouter in late 2026; saved preferences store the tier
  /// name, not the slug, so users migrate automatically.)
  accurate('google/gemini-3.8-flash'),

  /// Cheaper & faster — Gemini 3.1 Flash Lite. Uses fewer credits per scan.
  /// Default.
  economy('google/gemini-3.1-flash-lite');

  const AiModel(this.slug);

  /// The exact OpenRouter model id used in API calls.
  final String slug;
}

const _prefKey = 'ai_model';

/// App-wide selected model. Defaults to the economy tier (cheaper per scan).
final ValueNotifier<AiModel> aiModel = ValueNotifier<AiModel>(AiModel.economy);

Future<void> initAiModel() async {
  final prefs = await SharedPreferences.getInstance();
  final stored = prefs.getString(_prefKey);
  aiModel.value = AiModel.values.firstWhere(
    (m) => m.name == stored,
    orElse: () => AiModel.economy,
  );
}

Future<void> setAiModel(AiModel model) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_prefKey, model.name);
  aiModel.value = model;
}
