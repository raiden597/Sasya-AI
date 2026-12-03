import 'package:flutter/material.dart';

/// Central color palette for Sasya AI.
///
/// Dark green agriculture theme, refined for eye comfort:
///  - Background lifted from near-black to a soft dark green-grey
///    (Material 3 dark themes avoid pure black to reduce eye strain / OLED smear).
///  - Surfaces are solid elevation steps rather than muddy translucent overlays.
///  - A single coherent green brand ramp.
///  - One semantic color each for success / warning / error / info, applied
///    consistently everywhere (replaces the previously ad-hoc 3 reds, 2 ambers…).
class AppColors {
  AppColors._();

  // ── Base / background ──────────────────────────────────────────────────
  /// App scaffold background — soft dark green-grey (was 0xFF10211A).
  static const Color background = Color(0xFF10211A);

  /// Slightly raised surface (cards, fields) — solid, replaces translucent 1D3525.
  static const Color surface = Color(0xFF16241C);

  /// Higher elevation / selected tiles.
  static const Color surfaceHigh = Color(0xFF1D3525);

  // ── Green brand ramp (dark → light) ────────────────────────────────────
  static const Color green900 = Color(0xFF1B4332); // deep header green
  static const Color green800 = Color(0xFF22543D); // header gradient end (softer)
  static const Color green700 = Color(0xFF2D6A4F); // borders / pills
  static const Color green600 = Color(0xFF40916C); // primary actions
  static const Color green500 = Color(0xFF52B788); // secondary / disabled-fg
  static const Color green400 = Color(0xFF74C69D); // secondary text
  static const Color green200 = Color(0xFFB7E4C7); // primary text / headings
  static const Color green100 = Color(0xFFD8F3DC); // on-primary text

  /// Border tone used on cards/dividers.
  static const Color border = Color(0xFF2D6A4F);

  // ── Semantic colors (one each, used everywhere) ────────────────────────
  static const Color success = Color(0xFF4ADE80);
  static const Color successText = Color(0xFFBBF7D0);

  static const Color warning = Color(0xFFFBBF24);
  static const Color warningText = Color(0xFFFDE68A);

  static const Color error = Color(0xFFF87171);
  static const Color errorText = Color(0xFFFCA5A5);
  static const Color errorStrong = Color(0xFFDC2626); // destructive bg (delete)

  static const Color info = Color(0xFF60A5FA);
  static const Color infoText = Color(0xFF93C5FD);

  // ── Severity (semantic, consistent across result + offline guide) ──────
  static const Color severityLow = success;        // 4ADE80
  static const Color severityMedium = Color(0xFFFACC15);
  static const Color severityHigh = error;         // F87171
  static const Color severityNone = green400;

  // ── Crop-icon accents (calendar + disease guide) ───────────────────────
  // Distinct hues for crop tiles; softened slightly from the originals.
  static const Color cropGold = Color(0xFFFBBF24);
  static const Color cropAmber = Color(0xFFFDE68A);
  static const Color cropOrange = Color(0xFFF97316);
  static const Color cropOrangeSoft = Color(0xFFFB923C);
  static const Color cropRed = Color(0xFFEF4444);
  static const Color cropRedSoft = Color(0xFFFF6B6B);
  static const Color cropGreenSoft = Color(0xFF86EFAC);
  static const Color cropMint = Color(0xFF34D399);
  static const Color cropPurple = Color(0xFFC084FC);
  static const Color cropViolet = Color(0xFF7C3AED);
  static const Color cropYellow = Color(0xFFFDE047);
  static const Color cropTan = Color(0xFFD4A96A);
  static const Color cropBrown = Color(0xFFA16207);
  static const Color cropTaupe = Color(0xFFB8977E);
  static const Color cropGrey = Color(0xFF9CA3AF);
  static const Color cropSlate = Color(0xFFCBD5E1);
  static const Color cropOffWhite = Color(0xFFE2E8F0);
  static const Color cropPaleYellow = Color(0xFFFEF08A);
  static const Color cropLightGrey = Color(0xFFE0E0E0);
}
