import 'package:material_ui/material_ui.dart';

import '../../domain/cardio/cardio_metrics.dart';
import '../../domain/cardio/cardio_modality.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/formatting.dart';
import 'cardio_choice.dart';

/// The details typed as numbers, in the order the sheets ask for them.
const numberMetrics = [
  CardioMetric.poolLength,
  CardioMetric.laps,
  CardioMetric.elevation,
  CardioMetric.incline,
  CardioMetric.level,
  CardioMetric.cadence,
  CardioMetric.strokeRate,
  CardioMetric.effort,
  CardioMetric.heartRate,
  CardioMetric.calories,
];

/// The number fields [modality] asks for.
List<CardioMetric> numberMetricsOf(CardioModality modality) => [
  for (final m in numberMetrics)
    if (modality.metrics.contains(m)) m,
];

String metricLabel(AppLocalizations l10n, CardioMetric metric) =>
    switch (metric) {
      CardioMetric.incline => l10n.cardioInclineField,
      CardioMetric.level => l10n.cardioLevelField,
      CardioMetric.cadence => l10n.cardioCadenceField,
      CardioMetric.strokeRate => l10n.cardioStrokeRateField,
      CardioMetric.heartRate => l10n.cardioHeartRateField,
      CardioMetric.elevation => l10n.cardioElevationField,
      CardioMetric.poolLength => l10n.cardioPoolField,
      CardioMetric.laps => l10n.cardioLapsField,
      CardioMetric.stroke => l10n.cardioStrokeField,
      CardioMetric.effort => l10n.cardioEffortField,
      _ => l10n.cardioCaloriesField,
    };

String strokeLabel(AppLocalizations l10n, SwimStroke stroke) =>
    switch (stroke) {
      SwimStroke.freestyle => l10n.cardioStrokeFreestyle,
      SwimStroke.breaststroke => l10n.cardioStrokeBreaststroke,
      SwimStroke.backstroke => l10n.cardioStrokeBackstroke,
      SwimStroke.butterfly => l10n.cardioStrokeButterfly,
      SwimStroke.mixed => l10n.cardioStrokeMixed,
    };

/// The number fields of a sheet and the stroke, read as [CardioMetrics].
class MetricFields {
  final _fields = {for (final m in numberMetrics) m: TextEditingController()};
  SwimStroke? stroke;

  TextEditingController operator [](CardioMetric metric) => _fields[metric]!;

  int? _whole(CardioMetric metric) => parseNumber(this[metric].text)?.round();
  double? _decimal(CardioMetric metric) =>
      parseNumber(this[metric].text)?.toDouble();

  /// What is typed; an effort is kept between 1 and 10.
  CardioMetrics get metrics => CardioMetrics(
    incline: _decimal(CardioMetric.incline),
    level: _decimal(CardioMetric.level),
    cadence: _whole(CardioMetric.cadence) ?? _whole(CardioMetric.strokeRate),
    heartRate: _whole(CardioMetric.heartRate),
    calories: _whole(CardioMetric.calories),
    elevation: _whole(CardioMetric.elevation),
    poolLength: _whole(CardioMetric.poolLength),
    laps: _whole(CardioMetric.laps),
    stroke: stroke,
    effort: _whole(CardioMetric.effort)?.clamp(1, 10),
  );

  void dispose() {
    for (final field in _fields.values) {
      field.dispose();
    }
  }
}

/// The fields [modality] asks for: a number field for each, and the
/// stroke as chips for a swim.
class MetricFieldList extends StatelessWidget {
  const MetricFieldList({
    required this.modality,
    required this.fields,
    required this.onStroke,
    super.key,
  });

  final CardioModality modality;
  final MetricFields fields;
  final ValueChanged<SwimStroke?> onStroke;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (modality.metrics.contains(CardioMetric.stroke))
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: CardioChoice<SwimStroke?>(
              key: const Key('cardio_stroke'),
              title: l10n.cardioStrokeTitle,
              values: const [null, ...SwimStroke.values],
              selected: fields.stroke,
              labelOf: (stroke) => stroke == null
                  ? l10n.cardioStrokeNotSet
                  : strokeLabel(l10n, stroke),
              onChanged: onStroke,
            ),
          ),
        for (final metric in numberMetricsOf(modality))
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: TextField(
              key: Key('cardio_detail_${metric.name}'),
              controller: fields[metric],
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: metricLabel(l10n, metric)),
            ),
          ),
      ],
    );
  }
}
