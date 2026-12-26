import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/prefs_provider.dart';
import '../../../data/providers.dart';
import '../../../data/workout_providers.dart';
import '../../../data/workout_repository.dart';
import '../../../domain/model/planned_set.dart';
import '../../../domain/model/routine.dart';
import '../../../domain/model/workout.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../domain/wellness/readiness_answer.dart';
import '../../../domain/wellness/readiness_apply.dart';
import '../../../domain/wellness/workout_readiness.dart';
import '../../program/program.dart';
import '../wellness_providers.dart';
import 'plan_started_today.dart';

final readinessApplierProvider = Provider(ReadinessApplier.new);

/// Puts the day's answer on a started workout and takes it off again
/// (docs/wellness/READINESS_PLAN.md §11.3, §11.4, §11.8). The workout's
/// mark is written first and is what keeps a workout from being changed
/// twice; it records what was changed, so *Undo* puts back exactly that.
class ReadinessApplier {
  ReadinessApplier(this._ref);

  final Ref _ref;

  /// The plan [workout] is trained by, before its own changes: the program
  /// day as the run plans it, or the plan a free workout carries; `null`
  /// when the run is not the workout's any more.
  Routine? dayOf(Workout workout) {
    final position = workout.position;
    if (position == null) return workout.plan;
    final run = _ref.read(runStateProvider).value;
    if (run == null || position.programId != run.run.program.id) return null;
    return run.progress.plan(position.weekNumber, position.dayId);
  }

  /// Applies [level] to [workout] and marks it; `null` when it could not
  /// be (a lighter program day whose run is gone).
  Future<WorkoutReadiness?> apply(
    Workout workout,
    ReadinessEase level, {
    ReadinessAnswer? answer,
  }) async {
    final day = dayOf(workout);
    final band = answer?.band;
    final score = answer?.score;
    if (day == null) {
      if (level == ReadinessEase.lighter) return null;
      final mark = WorkoutReadiness(level: level, band: band, score: score);
      await _workouts.setReadiness(workout.id, mark);
      return mark;
    }
    final applied = applyReadiness(
      level: level,
      day: day,
      free: workout.isFree,
      patches: workout.slotPatches,
      band: band,
      score: score,
      cardioOnly: answer?.cardioOnly ?? false,
    );
    // The workout screen opens meanwhile and loads again as the mark shows
    // up: the sets taken out and the reps in reserve are there by then.
    await _workouts.atOnce(() => _write(workout, applied));
    return applied.mark;
  }

  Future<void> _write(Workout workout, ReadinessApplication applied) async {
    await _workouts.setReadiness(workout.id, applied.mark);
    for (final MapEntry(key: slotId, value: cut) in applied.removals.entries) {
      final done = _exerciseOf(workout, slotId);
      final removed = done?.removedSets ?? const {};
      await _setRemoved(
        workout.id,
        exerciseId: done?.exerciseId ?? cut.exerciseId,
        slotId: slotId,
        removed: withWorkingRemoved(
          removed,
          removedWith(removed[SetType.working] ?? const [], cut.removed),
        ),
      );
    }
    if (applied.patches case final patches?) {
      await _workouts.setSlotPatches(workout.id, patches);
    }
    if (applied.plan case final plan?) {
      await _workouts.setPlan(workout.id, plan);
    }
  }

  /// A Smart workout started already eased (§11.6): its mark was written
  /// with it, so the applier leaves it alone; this takes out the working
  /// sets the cut [removed] from [plan] (by slot id), as *Go lighter* does,
  /// so *Undo* brings them back, and marks the day applied, so a second
  /// workout today is not eased again.
  Future<void> startedEased(
    String workoutId,
    Routine plan,
    Map<String, List<int>> removed,
  ) async {
    for (final MapEntry(key: slotId, value: cut) in removed.entries) {
      final slot = plan.slots.firstWhereOrNull((s) => s.id == slotId);
      if (slot == null) continue;
      await _setRemoved(
        workoutId,
        exerciseId: slot.exerciseId,
        slotId: slotId,
        removed: {SetType.working: cut},
      );
    }
    final day = _ref.read(wellnessTodayProvider);
    final prefs = await _ref.read(prefsProvider.future);
    final answer = prefs.wellness.planAnswers.on(day);
    if (answer == null || answer.appliedTo == workoutId) return;
    await _ref
        .read(prefsProvider.notifier)
        .set(
          ReadinessAnswers.settingsKeyOf(day),
          answer.markedApplied(workoutId).toJson(),
        );
  }

  /// *Undo* after the start (§11.3): the removed sets come back, the RIR
  /// patch and the held weights go (the mark goes, so the tips count
  /// again), logged sets stay, and the day's answer becomes *Train as
  /// planned*. `false` when the workout has no mark.
  Future<bool> undo(String workoutId) async {
    final workout = await _workouts.find(workoutId);
    final mark = workout?.readiness;
    if (workout == null || mark == null) return false;
    final day = dayOf(workout);
    if (day != null) {
      final rir = undoneReadiness(
        mark: mark,
        day: day,
        free: workout.isFree,
        patches: workout.slotPatches,
      );
      if (rir.patches case final patches?) {
        await _workouts.setSlotPatches(workout.id, patches);
      }
      if (rir.plan case final plan?) await _workouts.setPlan(workout.id, plan);
    }
    for (final MapEntry(key: slotId, value: ours) in mark.removed.entries) {
      final done = _exerciseOf(workout, slotId);
      if (done == null) continue;
      await _setRemoved(
        workout.id,
        exerciseId: done.exerciseId,
        slotId: slotId,
        removed: withWorkingRemoved(
          done.removedSets,
          removedAfterUndo(done.removedSets[SetType.working] ?? const [], ours),
        ),
      );
    }
    await _workouts.setReadiness(workout.id, null);
    await _answerAsPlanned(CalendarDay.of(workout.startedAt));
    return true;
  }

  Future<void> _answerAsPlanned(CalendarDay day) async {
    final prefs = await _ref.read(prefsProvider.future);
    final answer = prefs.wellness.planAnswers.on(day);
    if (answer == null) return;
    await _ref
        .read(prefsProvider.notifier)
        .set(
          ReadinessAnswers.settingsKeyOf(day),
          answer
              .withChoice(
                ReadinessChoice.asPlanned,
                at: _ref.read(clockProvider)().toUtc(),
              )
              .toJson(),
        );
  }

  Future<void> _setRemoved(
    String workoutId, {
    required String exerciseId,
    required String slotId,
    required Map<SetType, List<int>> removed,
  }) => _ref
      .read(workoutSessionRepositoryProvider)
      .setRemovedSets(
        workoutId,
        exerciseId: exerciseId,
        slotId: slotId,
        removedSets: removed,
      );

  WorkoutExercise? _exerciseOf(Workout workout, String slotId) =>
      workout.exercises.firstWhereOrNull((e) => e.slotId == slotId);

  WorkoutRepository get _workouts => _ref.read(workoutRepositoryProvider);
}

/// Today's workout once it is open: the one started last today and not
/// finished, imported ones left out.
final _openTodayProvider = StreamProvider<Workout?>((ref) async* {
  final workouts = ref.watch(workoutRepositoryProvider);
  final since = ref.watch(wellnessTodayProvider).at(0, 0);
  Future<Workout?> read() async {
    final id = await workouts.latestOpenWorkoutId(since: since);
    final workout = id == null ? null : await workouts.find(id);
    return workout?.importedFrom == null ? workout : null;
  }

  yield await read();
  await for (final _ in workouts.changes()) {
    yield await read();
  }
});

/// A level applied on its own, for the notice with *Undo* (§11.3).
class AutoApplied {
  const AutoApplied({
    required this.workoutId,
    required this.name,
    required this.level,
    this.score,
    this.cardioOnly = false,
  });

  final String workoutId;
  final String name;
  final ReadinessEase level;
  final int? score;

  /// Only the cardio was eased: *made easier*, not *made lighter*.
  final bool cardioOnly;
}

/// The last level applied on its own; the app's notice host shows it.
class AutoAppliedNotice extends Notifier<AutoApplied?> {
  @override
  AutoApplied? build() => null;

  void post(AutoApplied applied) => state = applied;
}

final autoAppliedProvider = NotifierProvider<AutoAppliedNotice, AutoApplied?>(
  AutoAppliedNotice.new,
);

/// Puts the day's answer on today's workout as it starts (§11.3): *Keep
/// weights* holds the weights (the mark alone), *Go lighter* takes a set
/// off each lift with three or more and adds a rep in reserve where the
/// plan sets RIR. With *Apply changes: On its own*, full confidence and no
/// answer yet, the level is applied and answered with `auto: true`, and a
/// notice says so with *Undo*. Once applied the day is not applied to a
/// second workout; the lifter can undo it from the workout.
///
/// Watched at the app's root: a hidden screen's subscriptions pause, and
/// the workout screen covers Today the moment the session starts.
final lighterSessionApplierProvider = Provider<void>((ref) {
  ref.listen(_openTodayProvider, (_, next) async {
    final workout = next.value;
    final prefs = ref.read(prefsProvider).value?.wellness;
    if (workout == null || prefs == null || workout.readiness != null) return;
    final today = CalendarDay.of(workout.startedAt);
    if (today != ref.read(wellnessTodayProvider)) return;
    var answer = prefs.planAnswers.on(today);
    final auto = answer == null
        ? answerOnItsOwn(
            ref,
            prefs,
            today,
            ref.read(readinessApplierProvider).dayOf(workout),
          )
        : null;
    if (auto != null) answer = auto;
    if (answer == null) return;
    // Given elsewhere once this workout was under way: nothing about it
    // changes any more, the day's next one gets it.
    if (answer.at case final at? when auto == null) {
      if (at.isAfter(workout.startedAt)) return;
    }
    // *Make it easier* is about the cardio: a lifting workout started on
    // that day is left as it is, and the cardio still gets it later.
    if (answer.cardioOnly && _hasLift(ref, workout)) return;
    final level = switch (answer.choice) {
      ReadinessChoice.hold => ReadinessEase.hold,
      ReadinessChoice.lighter => ReadinessEase.lighter,
      _ => null,
    };
    if (level == null) return;
    // Without a plan there is nothing to make lighter: the day's next
    // workout gets it.
    if (level == ReadinessEase.lighter &&
        ref.read(readinessApplierProvider).dayOf(workout) == null) {
      return;
    }
    final workouts = ref.read(workoutRepositoryProvider);
    if (answer.applied) {
      final ids = await workouts.ownWorkoutIdsSince(today.at(0, 0));
      // Given back by a workout thrown away, but not to one well under way.
      final isUnderWay = workout.exercises.any((e) => e.sets.isNotEmpty);
      if (answer.isUsedUp(ids) || isUnderWay) return;
    }
    // An answer written over on another device may have lost that it was
    // applied: a workout that carries a mark says so as well.
    if (await workouts.hasEasedWorkoutSince(today.at(0, 0))) return;
    // The day first, so a second change cannot apply it twice.
    await ref
        .read(prefsProvider.notifier)
        .set(
          ReadinessAnswers.settingsKeyOf(today),
          answer.markedApplied(workout.id).toJson(),
        );
    final applier = ref.read(readinessApplierProvider);
    final mark = await applier.apply(workout, level, answer: answer);
    if (auto == null || mark == null) return;
    ref
        .read(autoAppliedProvider.notifier)
        .post(
          AutoApplied(
            workoutId: workout.id,
            name: workout.name ?? applier.dayOf(workout)?.name ?? '',
            level: level,
            score: answer.score,
            cardioOnly: easedCardioOnly(mark),
          ),
        );
  });
});

bool _hasLift(Ref ref, Workout workout) {
  final day = ref.read(readinessApplierProvider).dayOf(workout);
  return day != null && hasLift(day);
}
