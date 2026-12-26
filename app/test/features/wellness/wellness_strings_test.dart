import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/wellness/biomarkers.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';
import 'package:soretoday/features/wellness/biomarkers/biomarker_text.dart';
import 'package:soretoday/l10n/generated/app_localizations_en.dart';

void main() {
  final l10n = AppLocalizationsEn();

  test('one set, one point: singular', () {
    expect(l10n.wlHardSets(1), '1 hard set × 3');
    expect(l10n.wlEasySets(1), '1 easy set × 1.5');
    expect(l10n.wlStrainPoints(1), '1 load point');
    expect(l10n.wlStrainSub(1), '1 point');
    expect(l10n.wlLoadWeekPlain(1), '1 point in 7 days');
    expect(
      l10n.wlLoadWeek(1, '0.10'),
      '1 point in 7 days · ×0.10 your usual week',
    );
    expect(
      l10n.wlLoadAgainst(1, 40),
      '1 point in the last 7 days against a usual week of 40.',
    );
  });

  test('more than one: plural', () {
    expect(l10n.wlHardSets(2), '2 hard sets × 3');
    expect(l10n.wlEasySets(4), '4 easy sets × 1.5');
    expect(l10n.wlStrainPoints(66), '66 load points');
    expect(l10n.wlStrainSub(0), '0 points');
  });

  test('the usual-day line says what the usual day reads', () {
    expect(
      l10n.wlScaleLine(30, 53),
      'Your usual training day is 30 points, so a day like it reads as 53.',
    );
  });

  test('a deviation is signed, unless it rounds to nothing', () {
    String temperature(double v) => markerAmount(
      l10n,
      Biomarker.temperature,
      v,
      kind: TemperatureKind.deviation.name,
    );
    expect(temperature(0.12), '+0.1 °C');
    expect(temperature(-0.2), '−0.2 °C');
    for (final v in [-0.04, -0.0, 0.0, 0.04]) {
      expect(temperature(v), '0.0 °C', reason: '$v');
    }
    expect(temperature(-0.06), '−0.1 °C');
  });
}
