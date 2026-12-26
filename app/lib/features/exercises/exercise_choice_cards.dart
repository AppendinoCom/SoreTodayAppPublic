import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../domain/choices/choice_progress.dart';
import '../../domain/model/choice_scale.dart';
import '../../domain/stats/exercise_sessions.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/choices/choice_look.dart';
import '../common/formatting.dart';
import '../common/sentence_case.dart';
import '../common/stats/stats_widgets.dart';
import 'exercise_choice_chart.dart';

/// The bests of an exercise logged on a list: the hardest value used and
/// the most reps done at each value. A row opens its workout.
class ExerciseChoiceRecords extends StatelessWidget {
  const ExerciseChoiceRecords({
    required this.sessions,
    required this.scale,
    this.estimateOf,
    super.key,
  });

  final List<ExerciseSession> sessions;
  final ChoiceScale scale;

  /// The estimated load of a value, shown under the hardest one: for an
  /// assisted exercise the body less the band. `null` when not known.
  final String? Function(String label)? estimateOf;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final records = choiceRecordsOf(sessions, scale);
    final hardest = records.hardest;
    if (hardest == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.exRecords),
        StatsCard(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Heading(l10n.choiceRecordHardest),
              _RecordRow(set: hardest, scale: scale),
              if (estimateOf?.call(hardest.label) case final estimate?)
                Padding(
                  key: const Key('band_estimate'),
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                  child: Text(
                    l10n.bandEstimatedLoad(estimate),
                    style: AppText.caption.copyWith(color: context.c.mu),
                  ),
                ),
              _Heading(l10n.choiceRecordMostReps),
              for (final set in records.mostReps)
                _RecordRow(set: set, scale: scale),
            ],
          ),
        ),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
    child: Text(
      text.upperIn(context),
      style: AppText.eyebrow.copyWith(color: context.c.li),
    ),
  );
}

class _RecordRow extends StatelessWidget {
  const _RecordRow({required this.set, required this.scale});

  final ChoiceSet set;
  final ChoiceScale scale;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final reps = set.reps;
    return InkWell(
      onTap: () => context.push(historyWorkoutRoute(set.workoutId)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: ChoiceChipLabel(
                label: set.label,
                value: scale.valueOf(set.label),
                style: AppText.bodyLg.copyWith(
                  color: c.tx,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (reps != null)
              Text(
                l10n.choiceRepsAt(reps),
                style: AppText.bodySm.copyWith(color: c.tx),
              ),
            const SizedBox(width: 10),
            Text(
              formatDay(set.at, l10n.localeName),
              style: AppText.caption.copyWith(color: c.mu),
            ),
          ],
        ),
      ),
    );
  }
}

/// How the value of an exercise logged on a list moved over time: the
/// hardest value of each workout as a step on the list, with its reps.
class ExerciseChoiceProgress extends StatelessWidget {
  const ExerciseChoiceProgress({
    required this.sessions,
    required this.scale,
    super.key,
  });

  final List<ExerciseSession> sessions;
  final ChoiceScale scale;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final points = choiceProgressOf(sessions, scale);
    if (points.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.exProgress),
        StatsCard(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ChoiceStepChart(points: points, scale: scale),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
                child: Text(
                  points.length == 1
                      ? l10n.exChartNeedsData
                      : l10n.choiceProgressHint,
                  style: AppText.caption.copyWith(color: context.c.mu),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
