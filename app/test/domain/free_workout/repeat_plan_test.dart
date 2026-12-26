import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/free_workout/free_plan.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/rep_target.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';

final _at = DateTime.utc(2026, 12, 1, 8);

LoggedSet _set(int index, {SetType type = SetType.working}) =>
    LoggedSet(type: type, index: index, loggedAt: _at, weight: 50, reps: 8);

String Function() _ids() {
  var next = 0;
  return () => 'id${next++}';
}

void main() {
  test('a program workout comes back as its exercises and sets', () {
    final workout = Workout(
      id: 'w',
      startedAt: _at,
      position: const ProgramPosition(
        programId: 'p',
        cycle: 1,
        weekNumber: 2,
        dayId: 'd',
      ),
      exercises: [
        WorkoutExercise(
          exerciseId: 'squat',
          slotId: 'p.s1',
          sets: [
            _set(0, type: SetType.warmup),
            _set(0),
            _set(1),
          ],
        ),
        const WorkoutExercise(exerciseId: 'curl', slotId: 'p.s2'),
      ],
    );
    final plan = repeatPlanOf(workout, name: 'Lower A', newId: _ids());
    expect(plan.id, 'id0');
    expect(plan.name, 'Lower A');
    expect([for (final s in plan.slots) s.exerciseId], ['squat']);
    expect(
      [for (final set in plan.slots.single.sets) set.type],
      [SetType.warmup, SetType.working, SetType.working],
    );
  });

  test('a free workout of a routine keeps the routine and its targets', () {
    final routine = Routine(
      id: 'r',
      name: 'Push',
      slots: [
        Slot(
          id: 's1',
          exerciseId: 'bench',
          sets: const [
            PlannedSet(reps: RepTarget.range(6, 8)),
            PlannedSet(reps: RepTarget.range(6, 8)),
          ],
        ),
        const Slot(id: 's2', exerciseId: 'fly', sets: [PlannedSet()]),
      ],
    );
    final workout = Workout(
      id: 'w',
      startedAt: _at,
      plan: routine,
      routineId: 'r',
      exercises: [
        WorkoutExercise(exerciseId: 'bench', slotId: 's1', sets: [_set(0)]),
      ],
    );
    final plan = repeatPlanOf(workout, name: 'Push', newId: _ids());
    expect(plan.id, 'r');
    expect([for (final s in plan.slots) s.exerciseId], ['bench']);
    expect(plan.slots.single.sets.first.reps, const RepTarget.range(6, 8));
  });

  test('nothing logged, nothing to do again', () {
    final workout = Workout(id: 'w', startedAt: _at);
    expect(repeatPlanOf(workout, name: '', newId: _ids()).slots, isEmpty);
  });
}
