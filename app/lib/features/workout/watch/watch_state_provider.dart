import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/language_providers.dart';
import '../../../domain/cardio/cardio_catalogue.dart';
import '../../cardio/cardio.dart';
import '../../settings/heart_zones_provider.dart';

import '../../../data/gym_providers.dart';
import '../../../data/prefs_provider.dart';
import '../../../data/providers.dart';
import '../../../data/recovery_providers.dart';
import '../../../data/watch/watch_channel.dart';
import '../../../data/tips_providers.dart';
import '../../../domain/gym/gym.dart';
import '../../../domain/library/movement.dart';
import '../../../domain/model/workout.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/tips/tip.dart';
import '../../../domain/watch/watch_rest.dart';
import '../../../domain/watch/watch_view.dart';
import '../../../domain/watch/watch_substitutes.dart';
import '../../../domain/watch/watch_view_builder.dart';
import '../../../domain/workout_sheet.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../tips/readiness_banner.dart';
import '../../../domain/workout_sheet/sheet_tips.dart';
import '../../program/run_state.dart';
import '../load_workout_view.dart';
import '../rest/rest_timer_controller.dart';
import '../entered_sets.dart';
import '../tips/tip_providers.dart';
import '../workout_controller.dart';
import 'watch_offline.dart';

/// How long an unfinished workout counts as in progress for the watch.
const watchOpenWindow = Duration(hours: 12);

final watchChannelProvider = Provider((ref) => WatchChannel());

/// Which workouts the watch hears of: the one in progress on the phone
/// (of a program day or free) and the one finished last, each `null` when
/// there is none. Looked up again whenever a workout changes, so every way
/// a workout stops being open (finished, thrown away, deleted, data wiped)
/// reaches the watch as `workout: null`.
typedef WatchWorkoutIds = ({String? open, String? finished});

final watchWorkoutIdsProvider = StreamProvider.autoDispose<WatchWorkoutIds>((
  ref,
) async* {
  ref.watch(dataEpochProvider);
  final workouts = ref.watch(workoutRepositoryProvider);
  final clock = ref.watch(clockProvider);
  Future<WatchWorkoutIds> find() async {
    final since = clock().subtract(watchOpenWindow);
    return (
      open: await workouts.latestOpenWorkoutId(since: since),
      finished: await workouts.latestFinishedWorkoutId(since: since),
    );
  }

  // Listens before the first look-up: a change made meanwhile (an event
  // the watch queued while the app was not running, applied at launch)
  // must not be missed.
  final changes = StreamController<void>();
  final listening = workouts.changes().listen(changes.add);
  ref.onDispose(() {
    unawaited(listening.cancel());
    unawaited(changes.close());
  });
  yield await find();
  await for (final _ in changes.stream) {
    yield await find();
  }
});

/// What the watch shows: the workout in progress as the phone's workout
/// screen has it (the same sheets and weight tips), or, with none in
/// progress, the program day Today would start. `null` while loading.
final watchStateProvider = Provider.autoDispose<WatchState?>((ref) {
  final ids = ref.watch(watchWorkoutIdsProvider);
  if (!ids.hasValue) return null;
  final now = ref.read(clockProvider)();
  final (:open, :finished) = ids.requireValue;
  final language = ref.watch(appLanguageProvider).code;
  final workoutId = open;
  if (workoutId == null) {
    final run = ref.watch(runStateProvider);
    if (run.isLoading && !run.hasValue) return null;
    return WatchState(
      sentAt: now,
      language: language,
      today: watchTodayOf(ref.watch(appTextsProvider), run.value),
      preview: ref.watch(watchPreviewProvider).value,
      finishedId: finished,
    );
  }
  final view = ref.watch(workoutProvider(workoutId)).value;
  if (view == null) return null;
  final tips = <String, SlotTips>{
    for (final sheet in view.sheets)
      sheet.key: ref.watch(
        sheetTipsProvider((workoutId: workoutId, sheetKey: sheet.key)),
      ),
  };
  final aliases = ref.watch(watchAliasesProvider);
  // A rest started, moved, skipped or run out on the phone reaches the
  // watch at once, however it was started (a set, the Rest button).
  final rest = ref.watch(restTimerProvider)?.timer;
  return WatchState(
    sentAt: now,
    language: language,
    finishedId: finished,
    workout: watchWorkoutOf(
      ref,
      view,
      tips,
      entered: ref.watch(enteredSetsProvider(workoutId)),
      aliases: [
        for (final e in aliases.entries)
          if (e.value == workoutId) e.key,
      ],
    ).withRest(watchRestEndOf(rest, workoutId: workoutId, now: now)),
  );
});

/// Today's program day laid out as it would start now, for the watch to
/// start alone when no phone is in reach (W15); `null` outside a program.
final watchPreviewProvider = FutureProvider.autoDispose<WatchWorkout?>((
  ref,
) async {
  ref.watch(dataEpochProvider);
  final state = await ref.watch(runStateProvider.future);
  final next = state?.progress.next;
  if (state == null || next == null) return null;
  final now = ref.read(clockProvider)();
  final position = state.run.position(next.weekNumber, next.dayId);
  final view = await loadWorkoutView(
    ref,
    Workout(id: '', startedAt: now.toUtc(), position: position),
  );
  final history = await ref
      .read(tipsRepositoryProvider)
      .load(tipExerciseIds(view.sheets), before: now);
  final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
  final tips = tipsOfView(
    view,
    history,
    prefs: prefs,
    gym: ref.watch(activeGymProvider),
    now: now,
  );
  return watchWorkoutOf(ref, view, tips, day: position);
});

/// [view] as the watch shows it, with the weight [tips] of each exercise.
WatchWorkout watchWorkoutOf(
  Ref ref,
  WorkoutView view,
  Map<String, SlotTips> tips, {
  ProgramPosition? day,
  List<String> aliases = const [],
  EnteredValues entered = const {},
}) {
  final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
  final gym = ref.watch(activeGymProvider);
  final ours = '${view.workout.id}/';
  final trained = ref.watch(exerciseUseProvider).keys.toSet();
  return buildWatchWorkout(
    workout: view.workout,
    name:
        easedWorkoutTitle(ref.watch(appTextsProvider), view.cardioEase) ??
        ref
            .watch(appTextsProvider)
            .routineName(view.day?.name ?? view.workout.name ?? ''),
    weekNumber: view.workout.position?.weekNumber,
    sheets: view.sheets,
    exerciseNames: {
      for (final entry in view.exercises.entries) entry.key: entry.value.name,
    },
    tips: tips,
    grids: {
      for (final sheet in view.sheets)
        sheet.key: sheetGrid(
          sheet,
          view.exercises[sheet.exerciseId],
          gym,
          prefs,
        ),
    },
    starts: view.starts,
    entered: entered,
    bodyweight: {
      for (final sheet in view.sheets)
        if (isBodyweightExercise(view.exercises[sheet.exerciseId])) sheet.key,
    },
    substitutes: {
      for (final sheet in view.sheets)
        if (sheet.slot != null && !sheet.isSettled)
          sheet.key: _substitutesOf(
            ref.watch(appTextsProvider),
            view,
            sheet,
            gym,
            trained,
          ),
    },
    notes: {
      for (final sheet in view.sheets) sheet.key: view.coachingNoteOf(sheet),
    },
    // The note the phone's card shows (`OwnNoteLine`): the newest.
    ownNotes: {
      for (final sheet in view.sheets)
        if (view.notes[sheet.exerciseId]?.firstOrNull case final note?)
          sheet.key: note.text,
    },
    modalities: {
      for (final sheet in view.sheets)
        if (view.exercises[sheet.exerciseId] case final exercise?)
          sheet.key: ?modalityOfExercise(exercise),
    },
    clocks: view.workout.id.isEmpty
        ? const {}
        : {
            for (final MapEntry(:key, :value)
                in ref.watch(segmentClocksProvider).entries)
              if (key.startsWith(ours)) key.substring(ours.length): value,
          },
    zones: ref.watch(liveHeartZonesProvider),
    zoneAlerts: prefs.zoneAlerts,
    tracksEffort: view.tracksEffort,
    phaseHaptics: prefs.phaseHaptics,
    phaseCues: prefs.phaseCues,
    prefersWatchHeart:
        prefs.heartRateSource == HeartRateSource.automatic &&
        prefs.heartRatePrimary == HeartRatePrimary.watch,
    unit: prefs.weightUnit,
    weightStep: prefs.weightStep,
    timerEnabled: prefs.timerEnabled,
    day: day,
    aliases: aliases,
    focusKey: view.focusKey,
  );
}

List<WatchSubstitute> _substitutesOf(
  AppLocalizations l10n,
  WorkoutView view,
  ExerciseSheet sheet,
  Gym? gym,
  Set<String> trained,
) {
  final originalId = view.originalExerciseIdOf(sheet);
  return watchSubstitutes(
    currentId: sheet.exerciseId,
    original: originalId == sheet.exerciseId
        ? null
        : view.exercises[originalId],
    planned: view.alternativesOf(sheet),
    catalogue: view.exercises.values,
    gym: gym,
    trained: trained,
    reasonText: (reason) => switch (reason) {
      WatchSwapReason.original => l10n.waSwapOriginal,
      WatchSwapReason.planned => l10n.waSwapPlanned,
      WatchSwapReason.elsewhere => l10n.waSwapElsewhere,
      WatchSwapReason.sameMuscle => l10n.waSwapSameMuscle,
    },
  );
}

/// The program day the Today screen would start next; `null` outside a
/// program and once the cycle is done.
WatchToday? watchTodayOf(AppLocalizations l10n, RunState? state) {
  final next = state?.progress.next;
  if (state == null || next == null) return null;
  final plan = state.progress.plan(next.weekNumber, next.dayId);
  return WatchToday(
    name: l10n.plan(plan.name),
    exerciseCount: plan.slots.length,
    weekNumber: next.weekNumber,
  );
}
