import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_metrics.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/settings/distance_unit.dart';
import 'package:soretoday/features/cardio/cardio_labels.dart';
import 'package:soretoday/features/cardio/cardio_metric_fields.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  test('the new kinds have English names', () {
    expect(modalityLabel(l10n, CardioModality.swim), 'Swim');
    expect(modalityLabel(l10n, CardioModality.outdoorCycle), 'Ride outside');
    expect(modalityLabel(l10n, CardioModality.hike), 'Hike');
    expect(modalityLabel(l10n, CardioModality.other), 'Other activity');
  });

  test('a swim pace reads per 100 m', () {
    // 1500 s a kilometre is 2:30 a hundred metres.
    expect(
      paceText(l10n, 1500, CardioModality.swim, DistanceUnit.km),
      '2:30 /100 m',
    );
  });

  test('every detail a modality asks for has a label', () {
    for (final m in CardioModality.values) {
      for (final metric in numberMetricsOf(m)) {
        expect(metricLabel(l10n, metric), isNotEmpty);
      }
    }
    expect(metricLabel(l10n, CardioMetric.poolLength), 'Pool length (m)');
    expect(strokeLabel(l10n, SwimStroke.butterfly), 'Butterfly');
  });

  test('another activity asks for effort only, never incline or level', () {
    expect(numberMetricsOf(CardioModality.other), [
      CardioMetric.effort,
      CardioMetric.heartRate,
      CardioMetric.calories,
    ]);
    expect(
      numberMetricsOf(CardioModality.swim),
      isNot(contains(CardioMetric.incline)),
    );
  });
}
