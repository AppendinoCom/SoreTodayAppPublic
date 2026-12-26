import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/workout_sheet.dart';
import 'package:soretoday/domain/workout_sheet/weekly_progress.dart';

import '../tips/tips_support.dart';

ProgramPosition _at(int week, {int cycle = 1, String day = 'd1'}) =>
    ProgramPosition(programId: 'p', cycle: cycle, weekNumber: week, dayId: day);

final _plan = Routine(
  id: 'd1',
  name: 'Push',
  slots: [
    Slot(id: 's', exerciseId: 'bench', sets: [work('6-8'), work('6-8')]),
  ],
);

Workout _done(String id, ProgramPosition at, List<LoggedSet> sets) => Workout(
  id: id,
  startedAt: now.subtract(Duration(days: 30 - at.weekNumber * 7)),
  position: at,
  exercises: [WorkoutExercise(exerciseId: 'bench', slotId: 's', sets: sets)],
);

ExerciseSheet _today(List<LoggedSet> sets, {int week = 3}) =>
    buildWorkoutSheets(
      plan: _plan,
      workout: _done('today', _at(week), sets),
    ).single;

void main() {
  final weekTwo = _done('w2', _at(2), [logged(0, 80, 8), logged(1, 80, 7)]);

  test('compares the last working set with the same day a week before', () {
    final progress = weeklyProgressOf(
      _today([logged(0, 82.5, 8), logged(1, 82.5, 6)]),
      position: _at(3),
      earlier: [weekTwo],
    )!;

    expect(progress.previousWeek, 2);
    expect(progress.previousWeight, 80);
    expect(progress.percent, 3.1);
    expect(progress.isImprovement, isTrue);
  });

  test('waits for the last planned working set', () {
    expect(
      weeklyProgressOf(
        _today([logged(0, 82.5, 8)]),
        position: _at(3),
        earlier: [weekTwo],
      ),
      isNull,
    );
  });

  test('needs the same day and cycle a week before', () {
    final sheet = _today([logged(0, 75, 8), logged(1, 75, 8)]);

    expect(
      weeklyProgressOf(
        sheet,
        position: _at(3),
        earlier: [
          _done('other', _at(2, day: 'd2'), [logged(1, 80, 7)]),
          _done('cycle', _at(2, cycle: 2), [logged(1, 80, 7)]),
          _done('older', _at(1), [logged(1, 80, 7)]),
        ],
      ),
      isNull,
    );
    expect(
      weeklyProgressOf(sheet, position: _at(3), earlier: [weekTwo])!.percent,
      -6.3,
    );
  });

  test('says nothing in the first week or outside a program', () {
    final sheet = _today([logged(0, 75, 8), logged(1, 75, 8)], week: 1);

    expect(weeklyProgressOf(sheet, position: _at(1), earlier: []), isNull);
    expect(weeklyProgressOf(sheet, position: null, earlier: []), isNull);
  });
}
