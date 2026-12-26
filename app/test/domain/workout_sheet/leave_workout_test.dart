import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/workout_sheet/leave_workout.dart';

final _start = DateTime.utc(2026, 12, 9, 17);

Workout _workout({
  List<WorkoutExercise> exercises = const [],
  List<String>? order,
  Routine? plan,
  DateTime? completedAt,
}) => Workout(
  id: 'w',
  startedAt: _start,
  completedAt: completedAt,
  plan: plan,
  exerciseOrder: order,
  exercises: exercises,
);

void main() {
  const plain = LeaveContext();

  test('a workout only opened is thrown away quietly', () {
    expect(leaveActionOf(_workout(), plain), LeaveAction.discardQuietly);
  });

  test('a finished or vanished workout is just left', () {
    expect(
      leaveActionOf(_workout(completedAt: _start), plain),
      LeaveAction.leave,
    );
    expect(leaveActionOf(null, plain), LeaveAction.leave);
  });

  test('a logged set, a skip or a swap is work: the lifter is asked', () {
    final logged = _workout(
      exercises: [
        WorkoutExercise(
          exerciseId: 'press',
          sets: [LoggedSet(type: SetType.working, index: 0, loggedAt: _start)],
        ),
      ],
    );
    final skipped = _workout(
      exercises: const [WorkoutExercise(exerciseId: 'dip', isSkipped: true)],
    );
    expect(leaveActionOf(logged, plain), LeaveAction.ask);
    expect(leaveActionOf(skipped, plain), LeaveAction.ask);
  });

  test('exercises put in another order are work', () {
    expect(
      leaveActionOf(_workout(order: const ['b', 'a']), plain),
      LeaveAction.ask,
    );
  });

  test('a free plan changed since the screen opened is work', () {
    const before = Routine(id: 'r', name: 'Push');
    final opened = _workout(plan: before);
    final context = LeaveContext(planAtOpen: planKey(opened));
    expect(leaveActionOf(opened, context), LeaveAction.discardQuietly);
    final changed = _workout(
      plan: const Routine(id: 'r', name: 'Push 2'),
    );
    expect(leaveActionOf(changed, context), LeaveAction.ask);
  });

  test('typed values and running cardio timers are work', () {
    expect(
      leaveActionOf(_workout(), const LeaveContext(hasTypedValues: true)),
      LeaveAction.ask,
    );
    expect(
      leaveActionOf(_workout(), const LeaveContext(hasTimers: true)),
      LeaveAction.ask,
    );
  });
}
