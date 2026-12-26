import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/settings/weight_unit.dart';
import '../../domain/stats/exercise_sessions.dart';
import '../../domain/stats/progress_points.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/stats/charts.dart';
import '../common/stats/stats_format.dart';
import '../common/stats/stats_widgets.dart';

enum _Measure { oneRepMax, topSet, volume }

/// How an exercise moved over time: estimated one-rep max, top-set weight
/// or session volume, one dot per session.
class ExerciseProgressCard extends StatefulWidget {
  const ExerciseProgressCard({
    required this.sessions,
    required this.unit,
    super.key,
  });

  /// Oldest first.
  final List<ExerciseSession> sessions;
  final WeightUnit unit;

  @override
  State<ExerciseProgressCard> createState() => _ExerciseProgressCardState();
}

class _ExerciseProgressCardState extends State<ExerciseProgressCard> {
  var _measure = _Measure.oneRepMax;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final unit = widget.unit;
    final locale = l10n.localeName;
    final points = switch (_measure) {
      _Measure.oneRepMax => oneRepMaxPoints(widget.sessions),
      _Measure.topSet => topSetPoints(widget.sessions),
      _Measure.volume => volumePoints(widget.sessions),
    };
    // [kilograms] as this measure is written.
    String written(num kilograms) => switch (_measure) {
      _Measure.oneRepMax => formatEstimate(kilograms, unit, locale),
      _Measure.topSet => formatWeight(kilograms, unit, locale),
      _Measure.volume => formatVolume(kilograms, unit, locale),
    };
    String format(double shown) => written(unit.toKg(shown));
    // An intro or a deload week is no step back: the change is counted
    // between normal weeks, and those weeks are marked on the line.
    final judged = judgedPoints(points);
    final first = judged.firstOrNull?.value, last = judged.lastOrNull?.value;
    final change = first == null || last == null || judged.length < 2
        ? null
        : last - first;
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
                    _Measure.oneRepMax => l10n.exChartOneRm,
                    _Measure.topSet => l10n.exChartTopSet,
                    _Measure.volume => l10n.exChartVolume,
                  },
                ),
              ),
              if (last != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 14, 0, 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        written(last),
                        style: AppText.detailTitle.copyWith(
                          color: c.tx,
                          fontSize: 24,
                        ),
                      ),
                      if (change != null && change != 0) ...[
                        const SizedBox(width: 8),
                        _Change(isUp: change > 0, label: written(change.abs())),
                      ],
                    ],
                  ),
                ),
              if (points.isEmpty)
                _hint(context, l10n.exChartNoData)
              else ...[
                TrendChart(
                  points: [
                    for (final point in points)
                      (point.at, unit.fromKg(point.value)),
                  ],
                  formatValue: format,
                  marked: {
                    for (final (index, point) in points.indexed)
                      if (point.isEasyWeek) index,
                  },
                  markColor: c.bl,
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

/// The change from the first session to the last: green up, red down.
class _Change extends StatelessWidget {
  const _Change({required this.isUp, required this.label});

  final bool isUp;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final color = isUp ? c.gr : c.rd;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isUp ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
          size: 14,
          color: color,
        ),
        Text(
          label,
          style: AppText.secondary.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
