import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/run/day_status.dart';
import 'package:soretoday/domain/run/program_run.dart';
import 'package:soretoday/domain/run/run_progress.dart';

/// Two weeks of upper, rest, lower.
const _program = Program(
  id: 'p',
  name: 'P',
  days: [
    Routine(
      id: 'd1',
      name: 'Upper',
      slots: [Slot(id: 'd1.press', exerciseId: 'press')],
    ),
    Routine(id: 'd2', name: 'Rest'),
    Routine(
      id: 'd3',
      name: 'Lower',
      slots: [Slot(id: 'd3.squat', exerciseId: 'squat')],
    ),
  ],
  weeks: [ProgramWeek(), ProgramWeek()],
);

const _run = ProgramRun(cycle: 2, program: _program);

/// The same run with "up next" moved to a day on 10 January.
ProgramRun _pointedAt(int week, String dayId) => ProgramRun(
  cycle: 2,
  program: _program,
  pointer: RunPointer(
    weekNumber: week,
    dayId: dayId,
    setAt: DateTime.utc(2026, 1, 10),
  ),
);

Workout _workout(
  int week,
  String dayId,
  int day, {
  bool done = true,
  int cycle = 2,
}) => Workout(
  id: 'c$cycle-w$week-$dayId-$day',
  startedAt: DateTime.utc(2026, 1, day, 10),
  completedAt: done ? DateTime.utc(2026, 1, day, 11) : null,
  position: ProgramPosition(
    programId: 'p',
    cycle: cycle,
    weekNumber: week,
    dayId: dayId,
  ),
);

(int, String)? _next(List<Workout> workouts, [ProgramRun run = _run]) {
  final next = RunProgress(run, workouts).next;
  return next == null ? null : (next.weekNumber, next.dayId);
}

void main() {
  test('lists the training days of the cycle without rest days', () {
    final days = RunProgress(_run, const []).trainingDays;
    expect(
      [for (final day in days) (day.weekNumber, day.dayId)],
      [(1, 'd1'), (1, 'd3'), (2, 'd1'), (2, 'd3')],
    );
    expect(days.first.cycle, 2);
  });

  test('a fresh cycle starts at the first training day', () {
    expect(_next(const []), (1, 'd1'));
    expect(_next([_workout(2, 'd3', 1, cycle: 1)]), (1, 'd1'));
  });

  test('goes on after the last day trained', () {
    expect(_next([_workout(1, 'd1', 5)]), (1, 'd3'));
    expect(_next([_workout(1, 'd1', 5), _workout(1, 'd3', 7)]), (2, 'd1'));
  });

  test('a skipped day does not hold the run back', () {
    expect(_next([_workout(2, 'd1', 5)]), (2, 'd3'));
  });

  test('an unfinished workout is the one to continue', () {
    final workouts = [_workout(1, 'd1', 5), _workout(1, 'd3', 7, done: false)];
    expect(_next(workouts), (1, 'd3'));
    final progress = RunProgress(_run, workouts);
    expect(progress.isCompleted(1, 'd1'), isTrue);
    expect(progress.isCompleted(1, 'd3'), isFalse);
    expect(progress.workoutAt(1, 'd3')!.id, 'c2-w1-d3-7');
  });

  test('the cycle is done after its last training day', () {
    expect(_next([_workout(2, 'd3', 20)]), isNull);
  });

  group('moving "up next"', () {
    test('the day the lifter chose is up next', () {
      expect(_next([_workout(1, 'd1', 5)], _pointedAt(2, 'd3')), (2, 'd3'));
    });

    test('holds while an older workout is still open', () {
      final workouts = [_workout(1, 'd1', 5, done: false)];
      expect(_next(workouts, _pointedAt(2, 'd1')), (2, 'd1'));
    });

    test('a workout begun since takes over again', () {
      final begun = [_workout(2, 'd1', 12, done: false)];
      expect(_next(begun, _pointedAt(2, 'd1')), (2, 'd1'));
      final finished = [_workout(2, 'd1', 12)];
      expect(_next(finished, _pointedAt(2, 'd1')), (2, 'd3'));
      // Even one on another day than the chosen one.
      expect(_next([_workout(1, 'd1', 12)], _pointedAt(2, 'd3')), (1, 'd3'));
    });

    test('a rest day, a finished day or an unknown day is not followed', () {
      expect(_next(const [], _pointedAt(1, 'd2')), (1, 'd1'));
      expect(_next(const [], _pointedAt(9, 'd1')), (1, 'd1'));
      expect(_next([_workout(1, 'd1', 5)], _pointedAt(1, 'd1')), (1, 'd3'));
    });
  });

  test('tells where every day stands', () {
    final progress = RunProgress(_run, [
      _workout(1, 'd1', 5),
      _workout(1, 'd3', 7, done: false),
    ]);
    expect(progress.statusOf(1, 'd1'), DayStatus.done);
    expect(progress.statusOf(1, 'd2'), DayStatus.rest);
    expect(progress.statusOf(1, 'd3'), DayStatus.inProgress);
    expect(progress.statusOf(2, 'd1'), DayStatus.planned);
    expect(RunProgress(_run, const []).statusOf(1, 'd1'), DayStatus.upNext);
  });

  test('counts the week and the cycle', () {
    final progress = RunProgress(_run, [
      _workout(1, 'd1', 5),
      _workout(1, 'd3', 7),
      _workout(2, 'd1', 9, done: false),
      _workout(2, 'd3', 1, cycle: 1),
    ]);
    expect(progress.weekTally(1), (done: 2, skipped: 0, total: 2));
    expect(progress.weekTally(2), (done: 0, skipped: 0, total: 2));
    expect(progress.isWeekDone(1), isTrue);
    expect(progress.isWeekDone(2), isFalse);
    expect(progress.completedCount, 2);
    expect(progress.currentWeek, 2);
    expect(progress.isCycleDone, isFalse);
    expect(progress.lastFinished!.id, 'c2-w1-d3-7');
  });

  test('a finished cycle stays on its last week', () {
    final progress = RunProgress(_run, [_workout(2, 'd3', 20)]);
    expect(progress.isCycleDone, isTrue);
    expect(progress.currentWeek, 2);
  });
}
