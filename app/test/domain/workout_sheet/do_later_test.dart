import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/workout_sheet.dart';
import 'package:soretoday/domain/workout_sheet/do_later.dart';
import 'package:soretoday/domain/workout_sheet/sheet_order.dart';
import 'package:soretoday/domain/workout_sheet/sheet_progress.dart';

final _at = DateTime.utc(2026, 12, 25, 9);

Slot _slot(String id, {String? superset}) => Slot(
  id: id,
  exerciseId: id,
  sets: const [PlannedSet(type: SetType.working)],
  supersetGroup: superset,
);

WorkoutExercise _done(String id) => WorkoutExercise(
  exerciseId: id,
  slotId: id,
  sets: [LoggedSet(type: SetType.working, index: 0, loggedAt: _at, reps: 8)],
);

List<ExerciseSheet> _sheets(
  List<Slot> slots, {
  List<WorkoutExercise> done = const [],
  List<String>? order,
}) => buildWorkoutSheets(
  plan: Routine(id: 'd', name: 'Day', slots: slots),
  workout: Workout(
    id: 'w',
    startedAt: _at,
    exercises: done,
    exerciseOrder: order,
  ),
);

void main() {
  LaterMove? later(
    List<ExerciseSheet> sheets,
    String id, {
    Set<String> waiting = const {},
  }) => laterMoveOf(
    sheets,
    '$id/$id',
    canDoNow: (sheet) => !waiting.contains(sheet.exerciseId),
  );
  List<String> first(LaterMove? move) => [
    for (final sheet in move!.first) sheet.exerciseId,
  ];

  test('the next exercise takes the turn and leads back', () {
    final slots = [_slot('a'), _slot('b'), _slot('c')];
    final move = later(_sheets(slots), 'a');
    expect(first(move), ['b']);
    expect(move!.places, ['b', 'a', 'c']);
    // Once it is done, the exercise put off is up.
    final after = _sheets(slots, done: [_done('b')], order: move.places);
    expect(nextSheetKey(after, 'b/b'), 'a/a');
  });

  test('a finished exercise is passed over', () {
    final move = later(
      _sheets([_slot('a'), _slot('b'), _slot('c')], done: [_done('b')]),
      'a',
    );
    expect(first(move), ['c']);
    expect(move!.places, ['b', 'c', 'a']);
  });

  test('one that waits for the same equipment is passed over', () {
    final slots = [_slot('a'), _slot('b'), _slot('c')];
    final move = later(_sheets(slots), 'a', waiting: {'b'});
    expect(first(move), ['c']);
    expect(later(_sheets(slots), 'a', waiting: {'b', 'c'}), isNull);
  });

  test('from the last exercise it goes back to one still open above', () {
    final slots = [_slot('a'), _slot('b'), _slot('c')];
    final move = later(_sheets(slots, done: [_done('a')]), 'c');
    expect(first(move), ['b']);
    expect(move!.places, ['a', 'b', 'c']);
    final skipping = later(_sheets(slots), 'c');
    expect(first(skipping), ['a']);
    expect(skipping!.places, ['a', 'c', 'b']);
  });

  test('the only exercise left cannot be put off', () {
    expect(later(_sheets([_slot('a')]), 'a'), isNull);
    expect(
      later(_sheets([_slot('a'), _slot('b')], done: [_done('b')]), 'a'),
      isNull,
    );
  });

  test('a superset moves whole and is done whole', () {
    final slots = [
      _slot('a', superset: 'A'),
      _slot('b', superset: 'A'),
      _slot('c', superset: 'B'),
      _slot('d', superset: 'B'),
      _slot('e'),
    ];
    final move = later(_sheets(slots), 'b');
    expect(first(move), ['c', 'd']);
    expect(move!.places, ['c', 'd', 'a', 'b', 'e']);
    expect([
      for (final sheet in _sheets(slots, order: move.places)) sheetPlace(sheet),
    ], move.places);
    // Half of a superset is no turn of its own.
    expect(first(later(_sheets(slots), 'a', waiting: {'d'})), ['e']);
  });
}
