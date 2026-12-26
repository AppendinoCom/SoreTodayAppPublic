import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/history_providers.dart';
import '../../data/prefs_provider.dart';
import '../../data/providers.dart';
import '../../domain/cardio/cardio_progress.dart';
import '../../domain/free_workout/free_plan.dart';
import '../../domain/settings/app_prefs.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../cardio/cardio.dart';
import '../common/cardio_text.dart';
import '../common/sentence_case.dart';
import '../common/stats/stats_format.dart';
import '../common/stats/stats_widgets.dart';
import '../common/week_kind_widgets.dart';
import '../program/routines/routine_actions.dart';
import '../share/workout_share_sheet.dart';
import 'history_model.dart';
import 'history_workout_widgets.dart';
import '../common/glass/glass.dart';
import '../common/notice/notice.dart';

/// A past workout, read only.
class HistoryWorkoutScreen extends ConsumerWidget {
  const HistoryWorkoutScreen({required this.workoutId, super.key});

  final String workoutId;

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    HistoryEntry entry,
  ) async {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final notices = Notices.of(context);
    final setCount = entry.workout.exercises.fold(
      0,
      (count, exercise) => count + exercise.sets.length,
    );
    final isSure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.histDeleteTitle),
        content: Text(l10n.histDeleteBody(setCount)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: c.rd),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (isSure != true) return;
    await ref.read(historyRepositoryProvider).deleteWorkout(workoutId);
    if (!context.mounted) return;
    context.pop();
    notices.show(l10n.histWorkoutDeleted);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final entries = ref.watch(historyEntriesProvider);
    final entry = entries.value
        ?.where((entry) => entry.workout.id == workoutId)
        .firstOrNull;
    if (entry == null) {
      return PageScaffold(
        extendBodyBehindAppBar: true,
        appBar: GlassAppBar(),
        body: Center(
          child: entries.isLoading
              ? const CircularProgressIndicator()
              : EmptyHint(
                  icon: Icons.event_busy_rounded,
                  title: l10n.histNotFound,
                ),
        ),
      );
    }
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        actions: [
          IconButton(
            tooltip: l10n.shareAction,
            icon: const Icon(Icons.ios_share_rounded),
            onPressed: () =>
                showWorkoutShareSheet(context, workoutId: workoutId),
          ),
          IconButton(
            tooltip: l10n.histEditWorkout,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push(workoutEditRoute(workoutId)),
          ),
          IconButton(
            tooltip: l10n.histDeleteWorkout,
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _delete(context, ref, entry),
          ),
        ],
      ),
      body: _Body(entry: entry),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.entry});

  final HistoryEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final locale = l10n.localeName;
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final exercises = ref.watch(exerciseCatalogueProvider).value ?? const {};
    final programs = ref.watch(programsProvider).value ?? const {};
    final notes =
        ref.watch(workoutNotesProvider(entry.workout.id)).value ?? const {};
    final workout = entry.workout;
    final position = workout.position;
    final start = workout.startedAt.toLocal();
    final plan = planOfWorkout(programs, workout);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32).underBars(context),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (position != null)
                Text(
                  [
                    positionLabel(l10n, position),
                    ?programs[position.programId]?.name,
                  ].join(' · ').upperIn(context),
                  style: AppText.eyebrow.copyWith(color: c.acd),
                ),
              const SizedBox(height: 4),
              Text(switch (entry.dayName) {
                final name? => l10n.routineName(name),
                null =>
                  entry.workout.isFree ? l10n.rtFreeWorkout : l10n.freeWorkout,
              }, style: AppText.detailTitle.copyWith(color: c.tx)),
              if (entry.weekKind.isEasy) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    WeekKindBadge(entry.weekKind),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        weekKindHistoryNote(l10n, entry.weekKind) ?? '',
                        style: AppText.caption.copyWith(color: c.mu),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 4),
              Text(
                [
                  formatLongDay(start, locale),
                  DateFormat.Hm(locale).format(start),
                  if (workout.completedAt == null) l10n.histUnfinished,
                ].join(' · '),
                style: AppText.bodySm.copyWith(color: c.mu),
              ),
              if (workout.note case final note?) ...[
                const SizedBox(height: 10),
                Text(
                  note,
                  key: const ValueKey('history_workout_note'),
                  style: AppText.bodySm.copyWith(color: c.tx),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        WorkoutFacts(
          entry.isCardioOnly
              ? _cardioFacts(l10n, entry, prefs)
              : _liftingFacts(l10n, entry, prefs),
        ),
        const SizedBox(height: 12),
        _DoAgain(entry: entry),
        const SizedBox(height: 16),
        for (final logged in workout.exercises)
          if (logged.sets.any((set) => set.meters != null))
            OutingRouteCard(workoutId: workout.id, logged: logged),
        for (final logged in workout.exercises)
          if (logged.sets.isNotEmpty)
            PastExerciseCard(
              phases: cardioPhasesOfPlan(plan, logged),
              logged: logged,
              exercise: exercises[logged.exerciseId],
              unit: prefs.weightUnit,
              records: entry.records[logged.exerciseId] ?? const {},
              note: notes[logged.exerciseId],
              onOpen: () => context.push(exerciseRoute(logged.exerciseId)),
            ),
      ],
    );
  }
}

/// What a lifting workout came to: its time, sets, volume (or, for a run
/// with weights around it, distance) and records.
List<(String, String)> _liftingFacts(
  AppLocalizations l10n,
  HistoryEntry entry,
  AppPrefs prefs,
) {
  final totals = entry.totals;
  final locale = l10n.localeName;
  return [
    (
      l10n.histDuration,
      totals.duration == null ? '–' : formatDuration(l10n, totals.duration!),
    ),
    (
      l10n.histSetsLabel,
      totals.isWarmupOnly
          ? l10n.warmupCount(totals.warmupSets)
          : '${totals.sets}',
    ),
    // A run alone has no volume to show; its distance stands there.
    if (totals.volume > 0 || entry.cardio.meters == 0)
      (
        l10n.histVolume,
        // As the summary: warm-ups alone move no volume, not "0 kg".
        totals.isWarmupOnly
            ? '–'
            : formatVolume(totals.volume, prefs.weightUnit, locale),
      ),
    if (entry.cardio.meters > 0)
      (
        l10n.histDistance,
        formatDistance(entry.cardio.meters, prefs.distanceUnit, locale),
      ),
    // No records is no news: the tile shows only when there are some.
    if (entry.recordCount > 0) (l10n.histRecordsLabel, '${entry.recordCount}'),
  ];
}

/// What a workout of cardio alone came to, as the summary says it: the
/// time run, distance, heart rate, what was done of its rounds or blocks,
/// records. No sets, no volume.
List<(String, String)> _cardioFacts(
  AppLocalizations l10n,
  HistoryEntry entry,
  AppPrefs prefs,
) {
  final cardio = entry.cardio;
  final done = entry.cardioDone;
  final duration = entry.totals.duration;
  return [
    (
      l10n.histDuration,
      // The workout's own time, as the workout screen and summary show it.
      duration == null ? '–' : formatStopwatch(duration.inSeconds),
    ),
    if (cardio.meters > 0)
      (
        l10n.histDistance,
        formatDistance(cardio.meters, prefs.distanceUnit, l10n.localeName),
      ),
    if (cardio.heartRate case final bpm?)
      (l10n.summaryAvgHeart, l10n.devicesBpm(bpm)),
    if (done != null && done.rounds > 0)
      (
        l10n.summaryIntervals,
        l10n.cardioRoundsDone(done.roundsDone, done.rounds),
      )
    else if (done != null)
      (l10n.summaryBlocks, l10n.cardioBlocksDone(done.blocksDone, done.blocks)),
    // No records is no news: the tile shows only when there are some.
    if (entry.recordCount > 0) (l10n.histRecordsLabel, '${entry.recordCount}'),
  ];
}

/// Starts a free workout with the exercises and sets of this one. Absent
/// for a workout with nothing logged.
class _DoAgain extends ConsumerWidget {
  const _DoAgain({required this.entry});

  final HistoryEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final workout = entry.workout;
    final plan = repeatPlanOf(
      workout,
      name: entry.dayName ?? '',
      newId: const Uuid().v7,
    );
    if (plan.slots.isEmpty) return const SizedBox.shrink();
    return OutlinedButton.icon(
      key: const ValueKey('history_do_again'),
      onPressed: () => startFreeWorkout(
        context,
        ref,
        routine: plan,
        isStored: plan.id == workout.routineId,
      ),
      icon: const Icon(Icons.replay_rounded, size: 20),
      label: Text(l10n.histDoAgain),
    );
  }
}
