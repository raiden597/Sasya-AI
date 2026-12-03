import 'package:flutter_test/flutter_test.dart';
import 'package:sasya_ai/data/disease_database.dart';
import 'package:sasya_ai/services/dose_parser.dart';

void main() {
  test('single product', () {
    final o = parseDoseOptions(
        'Tricyclazole 75% WP (BEAM) — 0.6g/L water, 2 sprays 10 days apart');
    expect(o, hasLength(1));
    expect(o[0], hasLength(1));
    expect(o[0][0].product, 'Tricyclazole 75% WP (BEAM)');
    expect(o[0][0].perLitre, 0.6);
    expect(o[0][0].unit, 'g');
  });

  test('tank mix: both products in one option', () {
    final o = parseDoseOptions(
        'Copper Oxychloride 50% WP — 3g/L + Streptocycline 0.5g/L water');
    expect(o, hasLength(1));
    expect(o[0].map((c) => c.product),
        ['Copper Oxychloride 50% WP', 'Streptocycline']);
    expect(o[0].map((c) => c.perLitre), [3, 0.5]);
  });

  test('premixed product keeps its full "+" name', () {
    final o = parseDoseOptions(
        'Metalaxyl 8% + Mancozeb 64% WP (Ridomil Gold MZ) — 2.5g/L water');
    expect(o.single.single.product,
        'Metalaxyl 8% + Mancozeb 64% WP (Ridomil Gold MZ)');
    expect(o.single.single.perLitre, 2.5);
  });

  test('alternatives separated by "; or" become separate options', () {
    final o = parseDoseOptions(
        'Buprofezin 25% SC (Applaud) — 1mL/L water; or Imidacloprid 17.8% SL — 0.5mL/L');
    expect(o, hasLength(2));
    expect(o[0].single.product, 'Buprofezin 25% SC (Applaud)');
    expect(o[0].single.unit, 'mL');
    expect(o[1].single.product, 'Imidacloprid 17.8% SL');
    expect(o[1].single.perLitre, 0.5);
  });

  test('per-kg / per-acre doses are not treated as per-litre', () {
    expect(
        parseDoseOptions(
            'Carboxin 37.5% + Thiram 37.5% DS (Vitavax Power) — 2g/kg seed treatment'),
        isEmpty);
    final o = parseDoseOptions(
        'Carbendazim 50% WP — 2g/L soil drench; Trichoderma viride 2.5kg/acre soil application');
    expect(o, hasLength(1));
    expect(o[0].single.product, 'Carbendazim 50% WP');
  });

  test('every database entry parses to named products or nothing', () {
    for (final crop in DiseaseDatabase.crops) {
      final diseases = DiseaseDatabase.forCrop(crop);
      expect(diseases, isNotEmpty, reason: crop);
      for (final d in diseases) {
        for (final option in parseDoseOptions(d.pesticide)) {
          for (final c in option) {
            expect(c.product, isNotEmpty, reason: d.pesticide);
            expect(c.product, isNot(contains('/L')), reason: d.pesticide);
            expect(c.perLitre, greaterThan(0), reason: d.pesticide);
          }
        }
      }
    }
  });

  test('formatDoseAmount trims float noise and trailing zeros', () {
    expect(formatDoseAmount(0.4 * 15), '6');
    expect(formatDoseAmount(0.3), '0.3');
    expect(formatDoseAmount(22.5), '22.5');
    expect(formatDoseAmount(37.5), '37.5');
    expect(formatDoseAmount(45), '45');
  });
}
