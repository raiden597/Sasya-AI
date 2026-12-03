/// One product's per-litre dose, e.g. "Streptocycline" at 0.5 g/L.
class DoseComponent {
  final String product; // may be empty if no name precedes the dose
  final double perLitre;
  final String unit; // 'g' or 'mL'

  const DoseComponent(this.product, this.perLitre, this.unit);
}

final _doseRe = RegExp(
  r'(\d+(?:\.\d+)?)\s*(ml|g)\s*/\s*(?:litre|liter|l)\b',
  caseSensitive: false,
);

/// Parses a pesticide recommendation into spray options.
///
/// Segments separated by ';' are alternatives (use ONE of them). Inside a
/// segment, every "<n>g/L" / "<n>mL/L" is a product that goes into the same
/// tank (e.g. "Copper Oxychloride 3g/L + Streptocycline 0.5g/L"). Segments
/// with no per-litre dose (seed treatment "g/kg", "kg/acre", notes) are
/// dropped. Returns an empty list when nothing can be calculated.
List<List<DoseComponent>> parseDoseOptions(String text) {
  final options = <List<DoseComponent>>[];
  for (final segment in text.split(';')) {
    final components = <DoseComponent>[];
    var prevEnd = 0;
    for (final m in _doseRe.allMatches(segment)) {
      final value = double.tryParse(m.group(1)!);
      if (value != null && value > 0) {
        final unit = m.group(2)!.toLowerCase() == 'ml' ? 'mL' : 'g';
        components.add(DoseComponent(
          _productName(segment.substring(prevEnd, m.start),
              afterAnotherDose: prevEnd > 0),
          value,
          unit,
        ));
      }
      prevEnd = m.end;
    }
    if (components.isNotEmpty) options.add(components);
  }
  return options;
}

/// Extracts the product name from the text that precedes a dose, e.g.
/// "Tricyclazole 75% WP (BEAM) — " or " water + Streptocycline ".
///
/// A '+' only separates products when it follows an earlier dose in the same
/// segment ("3g/L + Streptocycline"). Before the first dose it is part of a
/// premixed product's name ("Metalaxyl 8% + Mancozeb 64% WP") and is kept.
String _productName(String raw, {required bool afterAnotherDose}) {
  var s = raw;
  if (afterAnotherDose) {
    final plus = s.indexOf('+');
    if (plus != -1) s = s.substring(plus + 1);
  }
  s = s.replaceFirst(RegExp(r'^[\s,.:–—-]*(or\s+)?', caseSensitive: false), '');
  final dash = s.indexOf('—');
  if (dash != -1) s = s.substring(0, dash);
  // Drop a trailing " at" / " @" ("Spray X at 2g/L") and dangling separators.
  return s
      .replaceFirst(
          RegExp(r'(\s+(at|@))?[\s,.:–—-]*$', caseSensitive: false), '')
      .trim();
}

/// Formats an amount with at most 2 decimals and no trailing zeros
/// (6.000000001 → "6", 0.30 → "0.3", 22.5 → "22.5").
String formatDoseAmount(double v) {
  var s = v.toStringAsFixed(2);
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
  return s;
}
