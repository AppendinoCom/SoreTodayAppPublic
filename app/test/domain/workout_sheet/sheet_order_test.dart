import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/workout_sheet.dart';
import 'package:soretoday/domain/workout_sheet/sheet_order.dart';

final _at = DateTime.utc(2026, 12, 8, 9);

Slot _slot(String exercise, {String? superset}) => Slot(
  id: 's.$exercise',
  exerciseId: exercise,
  sets: const [PlannedSet(), PlannedSet()],
  supersetGroup: superset,
);

final _day = Routine(
  id: 'd',
  name: 'Day',
  slots: [
    _slot('a'),
    _slot('b', superset: 'X'),
    _slot('c', superset: 'X'),
    _slot('d'),
  ],
);

LoggedSet _set(int index) =>
    LoggedSet(type: SetType.working, index: index, loggedAt: _at, reps: 8);

List<ExerciseSheet> _sheets({
  List<WorkoutExercise> done = const [],
  List<String>? order,
}) => buildWorkoutSheets(
  plan: _day,
  workout: Workout(
    id: 'w',
    startedAt: _at,
    exercises: done,
    exerciseOrder: order,
  ),
);

List<String> _keys(List<ExerciseSheet> sheets) => [
  for (final sheet in sheets) sheet.key,
];

void main() {
  test('without an order of its own the plan decides', () {
    expect(_keys(_sheets()), ['s.a/a', 's.b/b', 's.c/c', 's.d/d']);
  });

  test('the lifter\'s order wins; what it does not name comes last', () {
    final sheets = _sheets(
      done: const [WorkoutExercise(exerciseId: 'e')],
      order: ['s.d', 's.a'],
    );
    expect(_keys(sheets), ['s.d/d', 's.a/a', 's.b/b', 's.c/c', '/e']);
  });

  test('an exercise added outside the plan has a place of its own', () {
    final sheets = _sheets(
      done: const [WorkoutExercise(exerciseId: 'e')],
      order: ['/e', 's.a', 's.b', 's.c', 's.d'],
    );
    expect(_keys(sheets).first, '/e');
  });

  test('a superset is kept together where its first member is', () {
    final sheets = _sheets(order: ['s.c', 's.a', 's.d', 's.b']);
    expect(_keys(sheets), ['s.c/c', 's.b/b', 's.a/a', 's.d/d']);
  });

  test('what was logged before a swap stays with its slot', () {
    final sheets = _sheets(
      done: [
        WorkoutExercise(exerciseId: 'a', slotId: 's.a', sets: [_set(0)]),
        const WorkoutExercise(exerciseId: 'z', slotId: 's.a'),
      ],
      order: ['s.d', 's.a'],
    );
    expect(_keys(sheets).take(3), ['s.d/d', 's.a/z', 's.a/a']);
  });

  test('a superset is one row to move; a move gives the new order', () {
    final blocks = reorderBlocks(_sheets());
    expect(
      [for (final block in blocks) _keys(block)],
      [
        ['s.a/a'],
        ['s.b/b', 's.c/c'],
        ['s.d/d'],
      ],
    );
    expect(placesAfterMove(blocks, 1, 0), ['s.b', 's.c', 's.a', 's.d']);
    expect(placesAfterMove(blocks, 0, 2), ['s.b', 's.c', 's.d', 's.a']);
  });

  test('a free plan takes the order of its slots', () {
    final plan = withSlotOrder(_day, ['s.d', 's.a']);
    expect(
      [for (final slot in plan.slots) slot.id],
      ['s.d', 's.a', 's.b', 's.c'],
    );
  });

  test('the order travels with the workout', () {
    final workout = Workout(
      id: 'w',
      startedAt: _at,
      exerciseOrder: const ['s.b', 's.a'],
    );
    expect(Workout.fromJson(workout.toJson()).exerciseOrder, ['s.b', 's.a']);
    expect(
      Workout.fromJson(Workout(id: 'w', startedAt: _at).toJson()).exerciseOrder,
      isNull,
    );
  });
}
