import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/program_repository.dart';
import '../../data/providers.dart';
import '../../domain/model/exercise.dart';
import '../../domain/model/week_kind.dart';
import '../../domain/model/workout.dart';
import '../../domain/run/program_run.dart';
import '../../domain/run/run_progress.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../domain/run/leftover_behavior.dart';
import '../../domain/run/run_rules.dart';
import '../../domain/run/week_leftover.dart';
import 'leftover/leftover_providers.dart';

/// The run the lifter is on and how far they are in its current cycle:
/// what the Today screen, the Program tab and the day detail show.
class RunState {
  const RunState({
    required this.run,
    required this.progress,
    required this.exercises,
    this.lastFinished,
  });

  final ProgramRun run;
  final RunProgress progress;
  final Map<String, Exercise> exercises;

  /// The workout finished last, of any program or none.
  final FinishedWorkout? lastFinished;
}

/// `null` while the lifter follows no program.
final runStateProvider = FutureProvider<RunState?>((ref) async {
  ref.watch(dataEpochProvider);
  final programs = ref.watch(programRepositoryProvider);
  final run = await programs.activeRun();
  if (run == null) return null;
  final workouts = await ref
      .watch(workoutRepositoryProvider)
      .ofRun(run.program.id, run.cycle);
  return RunState(
    run: run,
    progress: RunProgress(run, workouts),
    exercises: await ref.watch(exerciseCatalogueProvider.future),
    lastFinished: await programs.latestFinishedWorkout(),
  );
});

final runControllerProvider = Provider(RunController.new);

/// What the lifter can do with the run. Every change loads the run again.
class RunController {
  RunController(this._ref);

  final Ref _ref;

  ProgramRepository get _programs => _ref.read(programRepositoryProvider);

  DateTime get _now => _ref.read(clockProvider)();

  /// The id of the workout of a day of the run: the one already there, or
  /// a new one started now.
  Future<String> openWorkout(RunState state, int week, String dayId) async {
    final existing = state.progress.workoutAt(week, dayId);
    if (existing != null) return existing.id;
    final workout = await _ref
        .read(workoutRepositoryProvider)
        .start(position: state.run.position(week, dayId), at: _now);
    refresh();
    return workout.id;
  }

  Future<void> pause(RunState state) async {
    await _programs.setPaused(state.run.program.id, _now);
    refresh();
  }

  Future<void> resume(RunState state) async {
    if (state.run.startsOn != null) {
      await _programs.startNow(state.run.program.id, DateTime.now());
    } else {
      await _programs.setPaused(state.run.program.id, null);
    }
    refresh();
  }

  /// Begins the cycle after this one; the log of this one stays.
  Future<void> startNextCycle(RunState state) async {
    final programId = state.run.program.id;
    final cycle = nextCycleNumber(
      state.run.cycle,
      await _programs.loggedCycles(programId),
    );
    await _programs.setCycle(programId, cycle);
    refresh();
  }

  /// Deletes what was logged in the current cycle and starts it over.
  Future<void> restartCycle(RunState state) async {
    final run = state.run;
    await _programs.deleteCycleWorkouts(run.program.id, run.cycle);
    await _programs.setPointer(run.program.id, null);
    await _programs.setSkipped(run.program.id, [
      for (final day in run.skipped)
        if (day.cycle != run.cycle) day,
    ]);
    // The training log changed for every screen that shows it.
    _ref.read(dataEpochProvider.notifier).bump();
  }

  /// Makes a day the one to train next. Returns whether it could.
  Future<bool> moveUpNextTo(RunState state, int week, String dayId) async {
    if (!canMoveUpNextTo(state.progress, week, dayId)) return false;
    await _programs.setPointer(
      state.run.program.id,
      RunPointer(weekNumber: week, dayId: dayId, setAt: _now),
    );
    refresh();
    return true;
  }

  /// Skips [days] that are still open; gives back the ones it skipped,
  /// for an undo.
  Future<List<ProgramPosition>> skip(
    RunState state,
    Iterable<ProgramPosition> days,
  ) async {
    final open = [...days.where(state.progress.isOpen)];
    if (open.isEmpty) return const [];
    await _programs.setSkipped(
      state.run.program.id,
      skipDays(state.progress, open, _now),
    );
    refresh();
    return open;
  }

  /// Takes the skips of [days] back: "Do it anyway", or the undo of a
  /// skip. With [carryOn] the question about their week's leftover is
  /// answered with "carry on", so it is not asked again.
  Future<void> unskip(
    RunState state,
    Iterable<ProgramPosition> days, {
    required bool carryOn,
  }) async {
    final week = days.firstOrNull?.weekNumber;
    if (carryOn && week != null) {
      await answerLeftover(
        WeekLeftover(
          weekNumber: week,
          days: const [],
          nextWeekDay: null,
        ).keyOf(state.run.program.id, state.run.cycle),
        carryOn: true,
      );
    }
    await _programs.setSkipped(
      state.run.program.id,
      unskipDays(state.progress, days),
    );
    refresh();
  }

  /// Answers the leftover question of situation [key]: carry on for good,
  /// or later (until tomorrow).
  Future<void> answerLeftover(String key, {required bool carryOn}) async {
    final answer = LeftoverAnswer(
      key: key,
      carryOn: carryOn,
      day: CalendarDay.of(_now).toString(),
    );
    await _ref
        .read(settingsRepositoryProvider)
        .put(LeftoverAnswer.settingKey, answer.toJson());
    _ref.invalidate(leftoverSettingsProvider);
  }

  /// Marks week [week] of the run's program as [kind]. Everything counted
  /// from the training log (tips, history, charts) reads it again.
  Future<void> setWeekKind(RunState state, int week, WeekKind kind) async {
    await _programs.setWeekKind(state.run.program.id, week, kind);
    _ref.read(dataEpochProvider.notifier).bump();
  }

  void refresh() => _ref.invalidate(runStateProvider);
}
