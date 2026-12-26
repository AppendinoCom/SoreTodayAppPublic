import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/analysis/plan_analysis.dart';
import '../../common/recovery/body_figure.dart';
import '../editor/editor_parts.dart';
import 'analysis_parts.dart';
import 'analysis_text.dart';
import '../../common/shrink_text.dart';
import '../../../l10n/plan_texts_delegate.dart';

/// The graded muscles with their sets in [week]: weekly sets for a week,
/// the session's sets for a session.
Map<String, double> plannedSets(WeekAnalysis week) => {
  for (final muscle in gradedMuscles)
    muscle: week.week.isSession
        ? week.tally.days.firstOrNull?.muscleSets[muscle] ?? 0
        : week.tally.weeklySets(muscle),
};

/// The status of [muscle] in [week]: the worst of its own findings.
CheckStatus muscleStatus(WeekAnalysis week, String muscle) => worstOf([
  for (final f in week.findings)
    if (f.muscle == muscle &&
        (f.kind == CheckKind.muscleVolume ||
            f.kind == CheckKind.sessionMuscleSets))
      f.status,
]);

/// Each graded muscle as a bar of its sets over the shaded range its goal
/// asks for, coloured by how it came out. A tap shows what feeds it.
class VolumeBars extends StatelessWidget {
  const VolumeBars({required this.week, required this.words, super.key});

  final WeekAnalysis week;
  final AnalysisWords words;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final standard = words.check.settings.standard;
    final sets = plannedSets(week);
    Band bandOf(String muscle) => week.week.isSession
        ? Band(0, standard.sessionMuscleCap)
        : standard.weeklyBandOf(muscle);
    final scale =
        [
          for (final muscle in gradedMuscles) ...[
            sets[muscle]!,
            bandOf(muscle).max ?? 0,
          ],
        ].fold(0.0, (m, v) => v > m ? v : m) *
        1.1;
    return Column(
      children: [
        for (final muscle in gradedMuscles)
          InkWell(
            key: Key('analysis_volume_$muscle'),
            borderRadius: BorderRadius.circular(AppRadii.field),
            onTap: () => showMuscleDrill(context, week, words, muscle),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
              child: Row(
                children: [
                  SizedBox(
                    width: 92,
                    child: ShrinkText(
                      words.muscle(muscle),
                      style: AppText.secondary.copyWith(color: c.tx),
                    ),
                  ),
                  Expanded(
                    child: BandBar(
                      value: sets[muscle]!,
                      scale: scale,
                      band: bandOf(muscle),
                      color: statusColors(
                        context,
                        muscleStatus(week, muscle),
                      ).$1,
                    ),
                  ),
                  SizedBox(
                    width: 40,
                    child: Text(
                      words.numberBeside(sets[muscle]!, bandOf(muscle)),
                      textAlign: TextAlign.right,
                      style: AppText.counter.copyWith(color: c.tx),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// What feeds [muscle] in [week]: each exercise with its day and sets.
Future<void> showMuscleDrill(
  BuildContext context,
  WeekAnalysis week,
  AnalysisWords words,
  String muscle,
) => showEditorSheet<void>(
  context,
  (context) => _MuscleDrill(week: week, words: words, muscle: muscle),
);

class _MuscleDrill extends StatelessWidget {
  const _MuscleDrill({
    required this.week,
    required this.words,
    required this.muscle,
  });

  final WeekAnalysis week;
  final AnalysisWords words;
  final String muscle;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l10n = words.l10n;
    final isSession = week.week.isSession;
    final causes = week.tally.causesOf(muscle);
    final total = isSession
        ? week.tally.days.firstOrNull?.muscleSets[muscle] ?? 0
        : week.tally.weeklySets(muscle);
    final band = words.check.settings.standard.weeklyBandOf(muscle);
    final name = words.muscle(muscle);
    return SheetForm(
      key: const Key('analysis_drill'),
      title: isSession
          ? '$name: ${words.sets(total)}'
          : l10n.anDrillTitle(name, words.setsBeside(total, band)),
      subtitle: isSession || !gradedMuscles.contains(muscle)
          ? null
          : l10n.anDrillTarget(
              words.number(band.min ?? 0),
              words.number(band.max ?? 0),
            ),
      children: [
        if (causes.isEmpty)
          Text(
            l10n.anDrillEmpty(name),
            style: AppText.bodySm.copyWith(color: c.mu),
          ),
        for (final cause in causes)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        words.check.exerciseName(cause.exerciseId),
                        style: AppText.cardTitleSm.copyWith(color: c.tx),
                      ),
                      if (!isSession)
                        Text(
                          words.l10n.plan(
                            words.check.dayName(week, cause.dayId),
                          ),
                          style: AppText.caption.copyWith(color: c.mu),
                        ),
                    ],
                  ),
                ),
                Text(
                  words.sets(cause.sets),
                  style: AppText.counter.copyWith(color: c.tx),
                ),
              ],
            ),
          ),
        if (causes.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.anDrillHelper,
              style: AppText.caption.copyWith(color: c.mu),
            ),
          ),
      ],
    );
  }
}

/// Sets a week at which a muscle of the figure takes the full colour.
const _fullColourSets = 20.0;

/// The body front and back, each muscle shaded by its planned sets. A tap
/// shows what feeds the muscle.
class PlannedFigure extends StatelessWidget {
  const PlannedFigure({required this.week, required this.words, super.key});

  final WeekAnalysis week;
  final AnalysisWords words;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final sets = week.tally.weeklyMuscleSets;
    Color colorOf(String muscle) {
      final value = sets[muscle] ?? 0;
      if (value <= 0) return c.seg;
      final share = (value / _fullColourSets).clamp(0.0, 1.0);
      return Color.lerp(c.seg, c.ac, 0.25 + 0.75 * share)!;
    }

    return Row(
      children: [
        for (final side in BodySide.values)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: BodyFigure.colored(
                key: Key('analysis_figure_${side.name}'),
                side: side,
                colorOf: colorOf,
                onMuscle: (muscle) =>
                    showMuscleDrill(context, week, words, muscle),
              ),
            ),
          ),
      ],
    );
  }
}
