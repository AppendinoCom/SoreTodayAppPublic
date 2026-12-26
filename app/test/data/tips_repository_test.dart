import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/tips_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';

import '../support/test_database.dart';

DateTime _day(int day, [int minute = 0]) =>
    DateTime.utc(2026, 1, day, 10, minute);

LoggedSet _set(
  int index,
  int day, {
  SetType type = SetType.working,
  num? weight = 50,
  int? reps = 8,
}) => LoggedSet(
  type: type,
  index: index,
  loggedAt: _day(day, 10 + index),
  weight: weight,
  reps: reps,
);

Workout _workout(String id, int day, List<WorkoutExercise> exercises) =>
    Workout(
      id: id,
      startedAt: _day(day),
      position: ProgramPosition(
        programId: 'p',
        cycle: 1,
        weekNumber: 1,
        dayId: id,
      ),
      exercises: exercises,
    );

void main() {
  late AppDatabase db;
  late TipsRepository tips;

  setUp(() async {
    db = testDatabase();
    tips = TipsRepository(db);
    await WorkoutRepository(db, newId: countingIds()).saveAll([
      _workout('a', 5, [
        WorkoutExercise(
          exerciseId: 'press',
          slotId: 'd1.press',
          sets: [
            _set(1, 5, weight: 52.5),
            _set(0, 5, type: SetType.drop, weight: 40),
            _set(0, 5),
            _set(0, 5, type: SetType.warmup, weight: 20),
          ],
        ),
        WorkoutExercise(exerciseId: 'curl', sets: [_set(0, 5, weight: 15)]),
      ]),
      _workout('b', 8, [
        WorkoutExercise(
          exerciseId: 'press',
          slotId: 'd3.press',
          sets: [_set(0, 8, weight: 55)],
        ),
        WorkoutExercise(exerciseId: 'row', sets: [_set(0, 8, weight: 70)]),
      ]),
      _workout('today', 12, [
        WorkoutExercise(
          exerciseId: 'press',
          slotId: 'd1.press',
          sets: [_set(0, 12, weight: 60)],
        ),
      ]),
    ]);
  });
  tearDown(() => db.close());

  test('loads the earlier workouts of the exercises, oldest first, with '
      'only those exercises', () async {
    final history = await tips.load({'press'}, exceptWorkoutId: 'today');

    expect([for (final workout in history.workouts) workout.id], ['a', 'b']);
    expect(history.workouts.first.startedAt, _day(5));
    expect(history.workouts.first.position!.dayId, 'a');
    expect(
      [for (final e in history.workouts.first.exercises) e.exerciseId],
      ['press'],
    );
    expect(history.workouts.first.exercises.single.slotId, 'd1.press');
  });

  test(
    'sets come back in set order, whatever order they were saved in',
    () async {
      final history = await tips.load({'press'}, exceptWorkoutId: 'today');
      final sets = history.workouts.first.exercises.single.sets;

      expect(
        [for (final set in sets) '${set.type.name} ${set.index} ${set.weight}'],
        ['warmup 0 20', 'working 0 50', 'working 1 52.5', 'drop 0 40'],
      );
    },
  );

  test('several exercises are loaded in one call', () async {
    final history = await tips.load({
      'press',
      'curl',
      'row',
    }, exceptWorkoutId: 'today');

    expect(history.of('curl').sessions, hasLength(1));
    expect(history.of('row').best(SetType.working, 0)!.weight, 70);
    expect(history.of('press').best(SetType.working, 0)!.weight, 55);
    expect(
      history.of('press', slotId: 'd1.press').best(SetType.working, 0)!.weight,
      50,
    );
  });

  test('without an excepted workout everything counts', () async {
    final history = await tips.load({'press'});

    expect(history.workouts, hasLength(3));
    expect(history.lastTrainedAt, _day(12, 10));
  });

  test('"before" leaves out later workouts', () async {
    final history = await tips.load({'press'}, before: _day(8));

    expect([for (final workout in history.workouts) workout.id], ['a']);
    expect(history.lastTrainedAt, _day(5, 11));
  });

  test('an exercise never trained has no workouts', () async {
    final history = await tips.load({'squat'}, exceptWorkoutId: 'today');

    expect(history.workouts, isEmpty);
    expect(history.of('squat').sessions, isEmpty);
  });

  test('the last training is the latest set of any exercise outside the '
      'current workout', () async {
    final history = await tips.load({'curl'}, exceptWorkoutId: 'today');

    expect(history.lastTrainedAt, _day(8, 10));
  });

  test('sets that hold nothing (skipped ones) are not training', () async {
    await WorkoutRepository(db, newId: () => 'late').saveAll([
      _workout('skipped', 10, [
        WorkoutExercise(
          exerciseId: 'row',
          sets: [_set(0, 10, weight: -1, reps: -1)],
        ),
      ]),
    ]);

    final history = await tips.load({'row'}, exceptWorkoutId: 'today');

    expect(history.lastTrainedAt, _day(8, 10));
  });

  test('nothing trained yet: no last training', () async {
    await db.delete(db.loggedSets).go();
    await db.delete(db.workoutExercises).go();
    await db.delete(db.workouts).go();

    final history = await tips.load({'press'});

    expect(history.workouts, isEmpty);
    expect(history.lastTrainedAt, isNull);
  });

  test('carries the progress-reference resets of the exercises', () async {
    await ExerciseRepository(db)
        .saveProgressResets({'press': _day(6), 'row': _day(9)});

    final history = await tips.load({
      'press',
      'curl',
    }, exceptWorkoutId: 'today');

    expect(history.resets, {'press': _day(6)});
    // Workout "a" is the session the reference was taken on.
    expect(history.of('press').counted, hasLength(2));
    expect(history.of('curl').resetAt, isNull);
  });
}
