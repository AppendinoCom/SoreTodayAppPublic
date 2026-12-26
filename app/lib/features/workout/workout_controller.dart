import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/account/plan_manager_providers.dart';
import '../../data/auto_backup/auto_backup_controller.dart';
import '../../data/gym_providers.dart';
import '../../data/history_providers.dart';
import '../../data/prefs_provider.dart';
import '../../data/providers.dart';
import '../../data/workout_providers.dart';
import '../../domain/cardio/cardio_metrics.dart';
import '../../domain/free_workout/free_plan.dart';
import '../../domain/model/exercise.dart';
import '../../domain/model/planned_set.dart';
import '../../domain/model/slot.dart';
import '../../domain/model/slot_change.dart';
import '../../domain/model/workout.dart';
import '../../domain/notes/note_order.dart';
import '../../domain/plan/edit/day_edit.dart';
import '../../domain/program_resolver.dart';
import '../../domain/rest/rest_rules.dart';
import '../../domain/rest/rest_timer.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/stats/exercise_sessions.dart';
import '../../domain/stats/records.dart';
import '../../domain/watch/watch_start.dart';
import '../../domain/workout_sheet.dart';
import '../../domain/workout_sheet/exercise_swap.dart';
import '../../domain/workout_sheet/sheet_progress.dart';
import '../../domain/workout_sheet/sheet_tips.dart';
import '../../domain/workout_sheet/workout_focus.dart';
import '../../domain/workout_sheet/workout_summary.dart';
import 'load_workout_view.dart';
import 'rest/rest_timer_controller.dart';
import 'workout_completion_actions.dart';
import 'workout_plan_actions.dart';
import 'workout_progress.dart';
import 'workout_set_removal.dart';
import 'workout_slot_edits.dart';
import 'workout_taken_actions.dart';
import 'workout_view.dart';

export 'workout_plan_actions.dart' show RoutineOffer;
export 'workout_view.dart';

final workoutProvider = AsyncNotifierProvider.autoDispose
    .family<WorkoutController, WorkoutView, String>(WorkoutController.new);

class WorkoutController extends AsyncNotifier<WorkoutView>
    with
        WorkoutPlanActions,
        WorkoutSlotEdits,
        WorkoutCompletionActions,
        WorkoutSetRemoval,
        WorkoutTakenActions {
  WorkoutController(this.workoutId);

  @override
  final String workoutId;

  /// Writes run one after another, so a quick edit cannot overtake the
  /// one before it.
  Future<void> _pending = Future.value();

  /// The open card. Until the lifter or the flow of the workout picks one,
  /// it is the exercise that is up.
  String? _openKey;
  bool _hasPickedOpen = false;

  /// The exercise in focus last (`focusSheetKey`): what the watch stays on
  /// while no card with sets left is open.
  String? _lastFocusKey;

  /// What the rows of each exercise start from, as picked on the watch
  /// (`WorkoutView.starts`).
  final _starts = <String, StartSource>{};

  /// A finished workout is being corrected (see [WorkoutView.isEditing]).
  bool _isEditing = false;

  RestTimerController get _rest => ref.read(restTimerProvider.notifier);
  DateTime get _now => ref.read(clockProvider)();

  @override
  Future<WorkoutView> build() {
    ref.watch(dataEpochProvider);
    // A rest written down with its set shows on the set's row.
    ref.listen(restRecordedProvider, (previous, next) => write(() async {}));
    // A Readiness mark put on or taken off from outside the screen (the
    // applier as the workout starts, Undo, sync) changes the banner, the
    // sets and the tips.
    ref.listen(workoutMarkProvider(workoutId), (previous, next) {
      if (previous?.hasValue == true && previous!.value != next.value) {
        write(() async {});
      }
    });
    // Effort turned on or off shows at once: the plan is laid out again.
    ref.listen(prefsProvider.select((prefs) => prefs.value?.trackEffort), (
      previous,
      next,
    ) {
      if (previous != null && next != null) write(() async {});
    });
    // The weights planned as a percentage are ones that can be loaded.
    ref.listen(prefsProvider, (_, _) => _reloadPercents());
    ref.listen(activeGymProvider, (_, _) => _reloadPercents());
    return _load();
  }

  void _reloadPercents() {
    final sheets = state.value?.sheets ?? const <ExerciseSheet>[];
    if (sheets.any((sheet) => percentMaxIdOf(sheet) != null)) {
      write(() async {});
    }
  }

  Future<WorkoutView> _load() async {
    final workout = await ref.read(workoutRepositoryProvider).find(workoutId);
    if (workout == null) throw const WorkoutNotFound();
    final view = await loadWorkoutView(
      ref,
      workout,
      isEditing: _isEditing,
      openKeyOf: (sheets) {
        if (!_hasPickedOpen) {
          _openKey = workout.completedAt == null
              ? focusSheetKey(sheets, lastFocusKey: _lastFocusKey)
              : _isEditing
              ? editSheetKey(sheets)
              : null;
        } else if (_openKey != null && !sheets.any((s) => s.key == _openKey)) {
          _openKey = null;
        }
        return _openKey;
      },
    );
    return _withOpen(view);
  }

  @override
  void open(String? key) {
    _hasPickedOpen = true;
    _openKey = key;
    final view = state.value;
    if (view != null) state = AsyncData(_withOpen(view));
  }

  /// The rows of the exercise [key] start from [source] (picked on the
  /// watch): the phone shows and logs the same starting values.
  void chooseStart(String key, StartSource source) {
    _starts[key] = source;
    final view = state.value;
    if (view != null) state = AsyncData(_withOpen(view));
  }

  /// A tap on a card's header: opens it, or closes it when it is open.
  void toggle(String key) => open(_openKey == key ? null : key);

  /// [view] with the open card and the exercise in focus, which the watch
  /// shows: one rule for both (`focusSheetKey`).
  WorkoutView _withOpen(WorkoutView view) {
    final focus = view.isFinished
        ? null
        : focusSheetKey(
            view.sheets,
            openKey: _openKey,
            lastFocusKey: _lastFocusKey,
          );
    // Only a focus picked (by the lifter or the flow of the workout) is
    // kept; until then it follows the plan, its order changed too.
    if (_hasPickedOpen) _lastFocusKey = focus ?? _lastFocusKey;
    return _copy(view, focus);
  }

  WorkoutView _copy(WorkoutView view, String? focus) => WorkoutView(
    workout: view.workout,
    program: view.program,
    day: view.day,
    plannedDay: view.plannedDay,
    tracksEffort: view.tracksEffort,
    runDay: view.runDay,
    baseDay: view.baseDay,
    sheets: view.sheets,
    exercises: view.exercises,
    notes: view.notes,
    openKey: _openKey,
    focusKey: focus,
    starts: Map.unmodifiable(_starts),
    isEditing: _isEditing,
  );

  /// Starts or ends correcting a finished workout.
  /// Editing opens a card, so a value can be corrected without first
  /// opening one.
  void setEditing(bool isEditing) {
    _isEditing = isEditing;
    final view = state.value;
    if (isEditing && view != null && _openKey == null) {
      _hasPickedOpen = true;
      _openKey = editSheetKey(view.sheets);
    }
    if (view != null) state = AsyncData(_withOpen(view));
  }

  /// Moves a finished workout to [startedAt] and makes it last [duration];
  /// its sets move with it.
  Future<void> setTimes(DateTime startedAt, Duration duration) => write(
    () => ref
        .read(workoutRepositoryProvider)
        .setTimes(workoutId, startedAt: startedAt, duration: duration),
  );

  /// Logs a set of [sheet], or changes it when it is logged already. A set
  /// logged for the first time may start a rest and move the workout on.
  ///
  /// [at] dates a set done elsewhere (on the watch); [startsRest] off
  /// keeps a set that arrives late from starting a rest now.
  @override
  Future<void> logSet(
    ExerciseSheet sheet,
    SetLine line,
    SetEntry entry, {
    DateTime? at,
    bool startsRest = true,
  }) async {
    final workout = state.value?.workout;
    // Logging a set goes on with a paused workout.
    if (workout != null && workout.isPaused && workout.completedAt == null) {
      await resume();
    }
    // A set added to a finished workout is dated within it, not today.
    final now = workout?.completedAt ?? at ?? _now;
    // From the first set on the open card stays the lifter's: finishing an
    // exercise with nothing after it must not close it under their fingers.
    _hasPickedOpen = true;
    final logged = line.logged;
    await write(
      () => ref
          .read(workoutRepositoryProvider)
          .logSet(
            workoutId,
            exerciseId: sheet.exerciseId,
            slotId: sheet.slotId,
            set: LoggedSet(
              type: line.type,
              index: line.index,
              loggedAt: logged?.loggedAt ?? now,
              modifiedAt: logged == null ? null : now,
              weight: entry.weight,
              weightText: entry.weightText,
              reps: entry.reps,
              seconds: entry.seconds,
              meters: entry.meters,
              rir: entry.rir,
              restSecondsActual: logged?.restSecondsActual,
              cardio: entry.cardio == null
                  ? logged?.cardio
                  : mergeMetrics(logged?.cardio, entry.cardio!),
            ),
          ),
    );
    final isFirst = logged == null && workout?.completedAt == null;
    if (isFirst && startsRest && ref.mounted) {
      await _afterFirstLog(sheet, line, now);
    }
  }

  Future<void> _afterFirstLog(
    ExerciseSheet before,
    SetLine line,
    DateTime now,
  ) async {
    await _rest.closeOpenRest(workoutId: workoutId, now: now);
    final view = state.value;
    final sheet = view?.sheetOf(before.key);
    if (view == null || sheet == null || !ref.mounted) return;
    final prefs = ref.read(prefsProvider).value ?? const AppPrefs();
    final decision = restAfterSet(
      sheets: view.sheets,
      sheet: sheet,
      line: line,
      isFirstLog: true,
      timerEnabled: prefs.timerEnabled,
    );
    final rest = decision.rest;
    if (rest != null) {
      _rest.start(
        rest,
        exerciseName: view.exercises[sheet.exerciseId]?.name,
        workoutId: workoutId,
        origin: RestOrigin(
          workoutId: workoutId,
          exerciseId: sheet.exerciseId,
          slotId: sheet.slotId,
          type: line.type,
          index: line.index,
        ),
      );
    }
    final next =
        decision.openNow ??
        (sheet.isSettled ? nextSheetKey(view.sheets, sheet.key) : null);
    if (next != null) open(next);
  }

  /// Starts the rest of [sheet] by hand.
  void startRest(ExerciseSheet sheet) => _rest.start(
    manualRest(sheet),
    exerciseName: state.value?.exercises[sheet.exerciseId]?.name,
    workoutId: workoutId,
  );

  Future<void> removeSet(ExerciseSheet sheet, SetLine line) => write(
    () => ref
        .read(workoutRepositoryProvider)
        .removeSet(
          workoutId,
          exerciseId: sheet.exerciseId,
          slotId: sheet.slotId,
          type: line.type,
          index: line.index,
          keepExercise: sheet.isSwapped,
        ),
  );

  /// The slot of [sheet] when its sets are the workout's own to change: a
  /// slot of the plan a free workout carries.
  Slot? _ownSlotOf(ExerciseSheet sheet) =>
      state.requireValue.workout.isFree ? sheet.slot : null;

  /// Adds a set of [type]: to the plan of a free workout, on top of the
  /// plan of a program's.
  Future<void> addSet(ExerciseSheet sheet, SetType type) {
    final own = _ownSlotOf(sheet);
    // Sets logged beyond the stored count (an imported workout, say) are
    // lines beyond the plan too: one more than all of them.
    final beyond = sheet.lines
        .where((line) => line.type == type && line.isExtra)
        .length;
    final stored = sheet.extraSets[type] ?? 0;
    return own == null
        ? _setExtraSets(sheet, type, (beyond > stored ? beyond : stored) + 1)
        : editPlan((plan) => withAddedSet(plan, own.id, type));
  }

  /// Takes the last set of [type] away again, logged or not: one the
  /// lifter added, or any set of a free workout.
  Future<void> removeAddedSet(ExerciseSheet sheet, SetType type) async {
    final last = sheet.lines.lastWhere((line) => line.type == type);
    final own = _ownSlotOf(sheet);
    if (!last.isExtra && own == null) return;
    if (last.isLogged) await removeSet(sheet, last);
    if (own != null && !last.isExtra) {
      return editPlan((plan) => withoutLastSet(plan, own.id, type));
    }
    final added = sheet.extraSets[type] ?? 0;
    if (added > 0) await _setExtraSets(sheet, type, added - 1);
  }

  Future<void> _setExtraSets(ExerciseSheet sheet, SetType type, int count) =>
      write(
        () => ref
            .read(workoutSessionRepositoryProvider)
            .setExtraSets(
              workoutId,
              exerciseId: sheet.exerciseId,
              slotId: sheet.slotId,
              extraSets: {...sheet.extraSets, type: count},
            ),
      );

  /// Passes on an exercise, or takes it up again. Skipping moves on to
  /// the next exercise.
  Future<void> setSkipped(
    ExerciseSheet sheet, {
    required bool isSkipped,
  }) async {
    await write(
      () => ref
          .read(workoutSessionRepositoryProvider)
          .setSkipped(
            workoutId,
            exerciseId: sheet.exerciseId,
            slotId: sheet.slotId,
            isSkipped: isSkipped,
          ),
    );
    final view = state.value;
    if (view == null || !ref.mounted) return;
    open(isSkipped ? nextSheetKey(view.sheets, sheet.key) : sheet.key);
  }

  /// Forgets what was logged of [sheet] in this workout. An exercise the
  /// lifter added themselves stays, with its sets empty again.
  Future<void> resetExercise(ExerciseSheet sheet) => write(() async {
    final session = ref.read(workoutSessionRepositoryProvider);
    final isAdded = sheet.isOutsidePlan && sheet.extraSets.isNotEmpty;
    await session.resetExercise(
      workoutId,
      exerciseId: sheet.exerciseId,
      slotId: sheet.slotId,
      keepExercise: sheet.isSwapped || isAdded,
    );
    if (isAdded) {
      await session.setExtraSets(
        workoutId,
        exerciseId: sheet.exerciseId,
        slotId: sheet.slotId,
        extraSets: sheet.extraSets,
      );
    }
  });

  /// Does [exerciseId] in the slot of [sheet]: in this workout only, or
  /// with [fromNowOn] on every day of the run from this one on. Choosing
  /// the program's own exercise goes back to the plan; an exercise of the
  /// lifter's own is logged the way they measure it (see `measurePatch`).
  /// In the middle of an exercise only the sets not done yet are asked
  /// for (see `setsDoneBeforeSwap`).
  @override
  Future<void> swapExercise(
    ExerciseSheet sheet,
    String exerciseId, {
    required bool fromNowOn,
  }) {
    final view = state.requireValue;
    final slot = sheet.slot!;
    // One made a moment ago is in the catalogue before it is in the view.
    final exercise = exerciseId == view.originalExerciseIdOf(sheet)
        ? null
        : ref.read(exerciseCatalogueProvider).value?[exerciseId] ??
              view.exercises[exerciseId];
    final swapped = applySlotPatch(slot, {
      ...swapExercisePatch(exerciseId, slot: slot),
      ...measurePatch(slot, exercise),
    });
    _hasPickedOpen = true;
    _openKey = '${slot.id}/$exerciseId';
    if (view.isFree) return _swapInOwnPlan(slot, swapped, exercise);
    final lasting =
        fromNowOn &&
        view.workout.position != null &&
        ref.read(planManagerProvider).value == null;
    return write(() async {
      if (lasting) {
        await _swapFromNowOn(view, sheet, exerciseId, exercise);
      } else {
        await _changeToday(view, slot.id, exercise);
      }
      await putInSlot(
        slot,
        swapped,
        isPlanned: lasting || exerciseId == slot.exerciseId,
      );
    });
  }

  /// Keeps the swap in the run from this workout's day on.
  Future<void> _swapFromNowOn(
    WorkoutView view,
    ExerciseSheet sheet,
    String exerciseId,
    Exercise? exercise,
  ) async {
    final position = view.workout.position!;
    final base = view.baseSlotOf(sheet) ?? sheet.slot!;
    final measure = measurePatch(base, exercise);
    await ref
        .read(slotChangeRepositoryProvider)
        .add(
          position.programId,
          SlotChange(
            slotId: base.id,
            cycle: position.cycle,
            weekNumber: position.weekNumber,
            dayId: position.dayId,
            patch: exerciseId == base.exerciseId
                ? null
                : {...swapExercisePatch(exerciseId, slot: base), ...measure},
            changedAt: _now,
          ),
        );
    if (measure.isEmpty) return _changeToday(view, base.id, null);
    // Sets changed for today were sets of another measure.
    await ref
        .read(workoutRepositoryProvider)
        .setSlotPatch(workoutId, base.id, null);
  }

  /// Leaves of today's own changes to the slot what still holds once
  /// [exercise] is done in it (see `changesAfterSwap`).
  Future<void> _changeToday(
    WorkoutView view,
    String slotId,
    Exercise? exercise,
  ) async {
    final workouts = ref.read(workoutRepositoryProvider);
    final planned = view.runDay?.slots.firstWhereOrNull((s) => s.id == slotId);
    final workout = await workouts.find(workoutId);
    if (workout == null || planned == null) return;
    final today = workout.slotPatches[slotId];
    final left = changesAfterSwap(today, planned: planned, exercise: exercise);
    if (const DeepCollectionEquality().equals(today ?? const {}, left)) return;
    await workouts.setSlotPatch(workoutId, slotId, left);
  }

  /// A free workout has no program to go back to: the exercise takes the
  /// slot of the plan the workout carries. All in one write: in between,
  /// the slot would still show the exercise that goes.
  Future<void> _swapInOwnPlan(Slot slot, Slot swapped, Exercise? exercise) =>
      write(() async {
        final workouts = ref.read(workoutRepositoryProvider);
        final workout = await workouts.find(workoutId);
        if (workout == null) return;
        final plan = freePlanOf(workout);
        final own = plan.slots.firstWhereOrNull((own) => own.id == slot.id);
        if (own != null) {
          final patch = {
            ...swapExercisePatch(swapped.exerciseId, slot: own),
            ...measurePatch(own, exercise),
          };
          await workouts.setPlan(
            workoutId,
            updateSlot(plan, applySlotPatch(own, patch)),
          );
        }
        await putInSlot(slot, swapped, isPlanned: true);
      });

  /// Writes a note on an exercise, or rewrites [editing]. A new note goes
  /// first, so it is the one the workout shows; editing keeps its place.
  Future<void> saveNote(
    String exerciseId,
    String text, {
    ExerciseNote? editing,
  }) {
    final now = _now;
    final note = ExerciseNote(
      exerciseId: exerciseId,
      text: text.trim(),
      createdAt: editing?.createdAt ?? now,
      editedAt: editing == null ? null : now,
      position: editing == null
          ? state.value?.workout.position
          : editing.position,
      sortOrder: editing?.sortOrder,
    );
    final notes = ref.read(exerciseRepositoryProvider);
    if (editing != null) return write(() => notes.saveNotes([note]));
    return write(() async {
      final added = addNoteFirst(state.value?.notes[exerciseId] ?? [], note);
      await notes.addNote(added.note, added.placed);
    });
  }

  /// Puts the notes of [exerciseId] in the order of [ordered]; the first
  /// is the one the workout shows.
  Future<void> orderNotes(String exerciseId, List<ExerciseNote> ordered) =>
      write(() async {
        final stored = state.value?.notes[exerciseId] ?? const [];
        final changed = notesToPlace(ordered, stored);
        if (changed.isEmpty) return;
        await ref.read(exerciseRepositoryProvider).placeNotes(changed);
      });

  Future<void> deleteNote(ExerciseNote note) =>
      write(() => ref.read(workoutExerciseNotesProvider).delete(note));

  /// Finishes the workout (at [at], or now) and tells what it came to.
  Future<WorkoutSummary> finish({DateTime? at}) async {
    final now = at ?? _now;
    _rest.stopFor(workoutId);
    _hasPickedOpen = true;
    _openKey = null;
    await write(
      () => ref.read(workoutRepositoryProvider).setCompleted(workoutId, now),
    );
    return summary();
  }

  /// Pauses the workout: its clock and its rest stand still until
  /// [resume], also across a restart of the app.
  Future<void> pause() async {
    _rest.hold(workoutId);
    await write(
      () => ref.read(workoutRepositoryProvider).pause(workoutId, _now),
    );
  }

  /// Goes on with a paused workout; the pause is left out of its time.
  Future<void> resume() async {
    await write(
      () => ref.read(workoutRepositoryProvider).resume(workoutId, _now),
    );
    _rest.release(workoutId);
  }

  /// Keeps the lifter's note on the whole workout; empty takes it off.
  Future<void> setNote(String note) =>
      write(() => ref.read(workoutRepositoryProvider).setNote(workoutId, note));

  Future<WorkoutSummary> summary() async {
    final workout = state.requireValue.workout;
    final best = await ref
        .read(workoutSessionRepositoryProvider)
        .bestWeights(
          {for (final exercise in workout.exercises) exercise.exerciseId},
          before: workout.startedAt,
          exceptWorkoutId: workout.id,
        );
    final distanceIds = {
      for (final sheet in state.requireValue.sheets)
        if (sheet.inputMode == SetInputMode.distance) sheet.exerciseId,
    };
    return WorkoutSummary.of(
      workout,
      now: _now,
      bestBefore: best,
      distanceIds: distanceIds,
      cardioBefore: await _cardioRecordsBefore(workout, distanceIds),
      cardioDone: state.requireValue.progress.cardio,
    );
  }

  /// The distance, time and pace records of [ids] before [workout].
  Future<Map<String, ExerciseRecords>> _cardioRecordsBefore(
    Workout workout,
    Set<String> ids,
  ) async {
    if (ids.isEmpty) return const {};
    final earlier = [
      for (final past in await ref.read(historyRepositoryProvider).workouts())
        if (past.id != workout.id && past.startedAt.isBefore(workout.startedAt))
          past,
    ];
    return {
      for (final id in ids)
        id: recordsOf(sessionsOf(id, earlier), byDistance: true),
    };
  }

  Future<void> reopen() {
    _hasPickedOpen = false;
    return write(
      () => ref.read(workoutRepositoryProvider).setCompleted(workoutId, null),
    );
  }

  /// Starts the workout over: nothing logged, skipped or swapped.
  Future<void> reset() {
    _rest.stopFor(workoutId);
    _hasPickedOpen = false;
    // Started over, it starts at the top: the focus before is forgotten.
    _lastFocusKey = null;
    _starts.clear();
    return write(
      () => ref.read(workoutSessionRepositoryProvider).reset(workoutId),
    );
  }

  /// Throws the workout away with everything logged in it: nothing of it
  /// reaches history, records or Health, and a program day stays to be
  /// done. A finished workout is not thrown away here. Its screen
  /// has nothing left to show after this.
  Future<void> discard() async {
    if (!canDiscardWorkout(state.requireValue)) return;
    _rest.stopFor(workoutId);
    await _pending;
    await ref.read(workoutRepositoryProvider).delete(workoutId);
  }

  @override
  Future<void> write(Future<void> Function() change) {
    final done = _pending.then((_) async {
      if (!ref.mounted) return;
      final before = state.value;
      await change();
      if (!ref.mounted) return;
      final view = await _load();
      if (!ref.mounted) return;
      state = AsyncData(view);
      if (workoutMovedOn(before, view)) {
        ref.read(autoBackupProvider.notifier).request();
      }
    });
    _pending = done.then((_) {}, onError: (Object _) {});
    return done;
  }
}
