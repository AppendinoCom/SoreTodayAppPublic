import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/run/day_status.dart';
import 'package:soretoday/domain/run/program_run.dart';
import 'package:soretoday/domain/run/run_progress.dart';
import 'package:soretoday/domain/run/run_rules.dart';

/// One week of upper, rest, lower.
const _run = ProgramRun(
  cycle: 3,
  program: Program(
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
  ),
);

Workout _workout(String dayId, {bool done = true, int cycle = 3}) => Workout(
  id: 'c$cycle-$dayId',
  startedAt: DateTime.utc(2026, 1, 5, 10),
  completedAt: done ? DateTime.utc(2026, 1, 5, 11) : null,
  position: ProgramPosition(
    programId: 'p',
    cycle: cycle,
    weekNumber: 1,
    dayId: dayId,
  ),
);

void main() {
  test('a day offers what fits where it stands', () {
    expect(dayActionOf(DayStatus.rest), DayAction.none);
    expect(dayActionOf(DayStatus.planned), DayAction.start);
    expect(dayActionOf(DayStatus.upNext), DayAction.start);
    expect(dayActionOf(DayStatus.inProgress), DayAction.resume);
    expect(dayActionOf(DayStatus.done), DayAction.open);
  });

  test('a new cycle is numbered past every cycle with workouts', () {
    expect(nextCycleNumber(1, const []), 2);
    expect(nextCycleNumber(2, const [1, 2]), 3);
    // An import can leave the run behind its own log.
    expect(nextCycleNumber(1, const [1, 2, 4]), 5);
  });

  test('"up next" moves to an open training day only', () {
    final progress = RunProgress(_run, [_workout('d1')]);
    // Lower is up next already.
    expect(progress.next!.dayId, 'd3');
    expect(canMoveUpNextTo(progress, 1, 'd3'), isFalse);
    expect(canMoveUpNextTo(progress, 1, 'd1'), isFalse, reason: 'finished');
    expect(canMoveUpNextTo(progress, 1, 'd2'), isFalse, reason: 'rest day');
    expect(canMoveUpNextTo(progress, 2, 'd1'), isFalse, reason: 'no week 2');

    final fresh = RunProgress(_run, const []);
    expect(canMoveUpNextTo(fresh, 1, 'd3'), isTrue);
  });

  test('restarting a cycle loses the workouts of that cycle only', () {
    final restart = CycleRestart.of(
      RunProgress(_run, [
        _workout('d1'),
        _workout('d3', done: false),
        _workout('d1', cycle: 2),
      ]),
    );
    expect(restart.cycle, 3);
    expect(restart.workoutCount, 2);
    expect(restart.finishedCount, 1);
    expect(restart.losesData, isTrue);
    expect(CycleRestart.of(RunProgress(_run, const [])).losesData, isFalse);
  });
}
