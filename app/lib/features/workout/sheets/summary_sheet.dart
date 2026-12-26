import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/model/exercise.dart';
import '../../../domain/settings/weight_unit.dart';
import '../../../domain/workout_sheet/workout_summary.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../cardio/cardio.dart';
import '../../common/cardio_text.dart';
import '../../common/formatting.dart';
import '../../common/sentence_case.dart';
import '../../common/unit_text.dart';
import '../../share/workout_share_sheet.dart';
import '../workout_text.dart';
import '../workout_widgets.dart';

/// A finished workout in a few numbers: how long it took, how much was
/// done (cardio apart from the lifted volume), and where the lifter went
/// heavier, further or faster than ever. [routineOffer] is
/// what a free workout can do for the lifter's routines. With a
/// [workoutId] the workout can be shared as an image.
Future<void> showSummarySheet(
  BuildContext context, {
  required WorkoutSummary summary,
  required Map<String, Exercise> exercises,
  required WeightUnit unit,
  Widget? routineOffer,
  String? workoutId,
}) => showAppSheet<void>(
  context,
  (context) => _SummarySheet(
    summary: summary,
    exercises: exercises,
    unit: unit,
    routineOffer: routineOffer,
    workoutId: workoutId,
  ),
);

class _SummarySheet extends ConsumerWidget {
  const _SummarySheet({
    required this.summary,
    required this.exercises,
    required this.unit,
    this.routineOffer,
    this.workoutId,
  });

  final WorkoutSummary summary;
  final Map<String, Exercise> exercises;
  final WeightUnit unit;

  /// What the workout can do for the lifter's routines, above the button
  /// that closes the sheet.
  final Widget? routineOffer;

  /// The workout to share as an image; `null` offers no sharing.
  final String? workoutId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final distance = ref.watch(distanceUnitProvider);
    final records = [
      for (final id in summary.recordExerciseIds)
        exercises[id]?.name ?? l10n.unknownExercise,
    ];
    final tiles = _tiles(l10n, summary, unit, distance);
    return SheetFrame(
      title: l10n.summaryTitle,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < tiles.length; i += 2) ...[
            if (i > 0) const SizedBox(height: 10),
            Row(
              children: [
                _Stat(label: tiles[i].$1, value: tiles[i].$2),
                if (i + 1 < tiles.length) ...[
                  const SizedBox(width: 10),
                  _Stat(label: tiles[i + 1].$1, value: tiles[i + 1].$2),
                ],
              ],
            ),
          ],
          if (summary.guided case final guided?) ...[
            const SizedBox(height: 10),
            Text(
              l10n.summaryInRange(
                intentLabel(l10n, guided.intent),
                (guided.range.inRange / 60).round(),
                (guided.range.measured / 60).round(),
              ),
              key: const Key('summary_in_range'),
              style: AppText.bodySm.copyWith(color: c.tx),
            ),
          ],
          if (records.isNotEmpty) ...[
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.emoji_events_rounded, size: 20, color: c.am),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.summaryRecords(records.join(', ')),
                    style: AppText.bodySm.copyWith(color: c.tx),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 18),
          if (routineOffer != null) ...[
            routineOffer!,
            const SizedBox(height: 8),
          ],
          if (workoutId case final id?) ...[
            OutlinedButton.icon(
              onPressed: () => showWorkoutShareSheet(context, workoutId: id),
              icon: const Icon(Icons.ios_share_rounded),
              label: Text(l10n.shareAction),
            ),
            const SizedBox(height: 8),
          ],
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.sheetDone),
          ),
        ],
      ),
    );
  }
}

/// The numbers of [summary] as labelled tiles. A workout of cardio alone
/// reads as a session: its one time, distance, heart rate and what was
/// done of its rounds or blocks; volume and sets are the lifting's only.
List<(String, String)> _tiles(
  AppLocalizations l10n,
  WorkoutSummary summary,
  WeightUnit unit,
  DistanceUnit distance,
) {
  final cardio = summary.cardio;
  final locale = l10n.localeName;
  final meters = (
    l10n.summaryDistance,
    formatDistance(cardio.meters, distance, locale),
  );
  if (summary.isCardioOnly) {
    final done = summary.cardioDone;
    return [
      (
        l10n.summaryDuration,
        // The workout's own time, as its header and history show it.
        formatStopwatch(summary.duration.inSeconds),
      ),
      if (cardio.meters > 0) meters,
      if (cardio.heartRate case final bpm?)
        (l10n.summaryAvgHeart, l10n.devicesBpm(bpm)),
      if (done != null && done.rounds > 0)
        (
          l10n.summaryIntervals,
          l10n.cardioRoundsDone(done.roundsDone, done.rounds),
        )
      else if (done != null)
        (
          l10n.summaryBlocks,
          l10n.cardioBlocksDone(done.blocksDone, done.blocks),
        ),
    ];
  }
  final volume = unit.fromKg(summary.volume).round();
  return [
    (l10n.summaryDuration, formatWorkoutTime(l10n, summary.duration)),
    (
      l10n.summaryVolume,
      summary.isWarmupOnly
          ? '–'
          : '${formatNumber(volume, locale)} ${unit.shownIn(locale)}',
    ),
    (l10n.summaryExercises, '${summary.exerciseCount}'),
    (
      l10n.summarySets,
      summary.isWarmupOnly
          ? l10n.warmupCount(summary.warmupSetCount)
          : '${summary.setCount}',
    ),
    if (!cardio.isEmpty) ...[
      cardio.meters > 0 ? meters : (l10n.summaryDistance, '–'),
      // The same clock as the workout's time, so the two never disagree
      // in how they read.
      (
        l10n.summaryCardioTime,
        formatWorkoutTime(l10n, Duration(seconds: cardio.seconds)),
      ),
    ],
  ];
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: c.inputBg,
          borderRadius: BorderRadius.circular(AppRadii.option),
          border: Border.all(color: c.bd),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label.upperIn(context),
              style: AppText.eyebrow.copyWith(color: c.mu),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value, style: AppText.section.copyWith(color: c.tx)),
            ),
          ],
        ),
      ),
    );
  }
}
