import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/stats/exercise_sessions.dart';
import '../../domain/stats/progress_points.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/cardio_text.dart';
import '../common/stats/charts.dart';
import '../common/stats/stats_widgets.dart';

enum _Measure { distance, pace, duration }

/// How an exercise done as cardio moved over time: the distance of each
/// session, its fastest pace (lower is better) or its time.
class ExerciseCardioProgressCard extends StatefulWidget {
  const ExerciseCardioProgressCard({
    required this.sessions,
    required this.unit,
    super.key,
  });

  /// Oldest first.
  final List<ExerciseSession> sessions;
  final DistanceUnit unit;

  @override
  State<ExerciseCardioProgressCard> createState() =>
      _ExerciseCardioProgressCardState();
}

class _ExerciseCardioProgressCardState
    extends State<ExerciseCardioProgressCard> {
  var _measure = _Measure.distance;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final unit = widget.unit;
    final locale = l10n.localeName;
    // Distances are charted in the lifter's unit, the rest as stored.
    final points = switch (_measure) {
      _Measure.distance => [
        for (final point in distancePoints(widget.sessions))
          (point.at, unit.fromMeters(point.value)),
      ],
      _Measure.pace => [
        for (final point in pacePoints(widget.sessions, unit))
          (point.at, point.value.toDouble()),
      ],
      _Measure.duration => [
        for (final point in durationPoints(widget.sessions))
          (point.at, point.value.toDouble()),
      ],
    };
    String written(double value) => switch (_measure) {
      _Measure.distance => formatDistance(unit.toMeters(value), unit, locale),
      _Measure.pace => formatPace(l10n, value, unit),
      _Measure.duration => formatStopwatch(value.round()),
    };
    final last = points.lastOrNull?.$2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.exProgress),
        StatsCard(
          padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: SegmentedPicker<_Measure>(
                  values: _Measure.values,
                  selected: _measure,
                  onChanged: (measure) => setState(() => _measure = measure),
                  labelOf: (measure) => switch (measure) {
                    _Measure.distance => l10n.exChartDistance,
                    _Measure.pace => l10n.exChartPace,
                    _Measure.duration => l10n.exChartDuration,
                  },
                ),
              ),
              if (last != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 14, 0, 6),
                  child: Text(
                    written(last),
                    style: AppText.detailTitle.copyWith(
                      color: c.tx,
                      fontSize: 24,
                    ),
                  ),
                ),
              if (points.isEmpty)
                _hint(context, l10n.exChartNoCardio)
              else ...[
                TrendChart(
                  points: points,
                  formatValue: written,
                  // Pace and time read as a clock on the axis too.
                  formatAxis: _measure == _Measure.distance
                      ? null
                      : (value) => formatStopwatch(value.round()),
                ),
                if (points.length == 1) _hint(context, l10n.exChartNeedsData),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _hint(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.fromLTRB(6, 12, 0, 6),
    child: Text(text, style: AppText.secondary.copyWith(color: context.c.mu)),
  );
}
