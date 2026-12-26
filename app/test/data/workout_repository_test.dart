import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';

import '../support/test_database.dart';

const _position = ProgramPosition(
  programId: 'p',
  cycle: 1,
  weekNumber: 2,
  dayId: 'd1',
);

LoggedSet _set(
  int index, {
  SetType type = SetType.working,
  num weight = 50,
  int day = 5,
}) => LoggedSet(
  type: type,
  index: index,
  loggedAt: DateTime.utc(2026, 1, day, 10, index),
  weight: weight,
  reps: 8,
  rir: 1.5,
);

Workout _workout(String id, int day, {num weight = 50}) => Workout(
  id: id,
  startedAt: DateTime.utc(2026, 1, day, 10),
  completedAt: DateTime.utc(2026, 1, day, 11),
  position: _position,
  exercises: [
    WorkoutExercise(
      exerciseId: 'press',
      slotId: 'd1.press',
      sets: [
        _set(0, type: SetType.warmup, weight: 20, day: day),
        _set(0, weight: weight, day: day),
        _set(1, weight: weight, day: day),
      ],
    ),
    WorkoutExercise(
      exerciseId: 'curl',
      sets: [_set(0, day: day)],
    ),
  ],
);

void main() {
  late AppDatabase db;
  late WorkoutRepository workouts;

  setUp(() {
    db = testDatabase();
    workouts = WorkoutRepository(db, newId: countingIds());
  });
  tearDown(() => db.close());

  test('a saved workout reads back as it was', () async {
    await workouts.saveAll([_workout('w1', 5, weight: 52.5)]);
    final read = (await workouts.find('w1'))!;
    expect(read.toJson(), _workout('w1', 5, weight: 52.5).toJson());
  });

  test('saving a workout again replaces it', () async {
    await workouts.saveAll([_workout('w1', 5)]);
    await workouts.saveAll([_workout('w1', 5, weight: 60)]);
    final read = (await workouts.find('w1'))!;
    expect(read.exercises, hasLength(2));
    expect(read.exercises.first.sets.last.weight, 60);
    expect(await db.select(db.loggedSets).get(), hasLength(4));
  });

  test('lists the workouts of a run cycle oldest first', () async {
    await workouts.saveAll([_workout('late', 9), _workout('early', 5)]);
    await workouts.start(at: DateTime.utc(2026, 1, 7));
    final run = await workouts.ofRun('p', 1);
    expect([for (final workout in run) workout.id], ['early', 'late']);
    expect(await workouts.ofRun('p', 2), isEmpty);
  });

  test('logging a set twice keeps the later values', () async {
    final workout = await workouts.start(
      position: _position,
      at: DateTime.utc(2026, 1, 5, 10),
    );
    Future<void> log(LoggedSet set) => workouts.logSet(
      workout.id,
      exerciseId: 'press',
      slotId: 'd1.press',
      set: set,
    );
    await log(_set(0));
    await log(_set(1));
    await log(_set(0, weight: 55));
    final press = (await workouts.find(workout.id))!.exercises.single;
    expect(press.slotId, 'd1.press');
    expect([for (final set in press.sets) set.weight], [55, 50]);
  });

  test('taking back the only set removes the exercise', () async {
    final workout = await workouts.start(at: DateTime.utc(2026, 1, 5, 10));
    await workouts.logSet(workout.id, exerciseId: 'curl', set: _set(0));
    await workouts.removeSet(
      workout.id,
      exerciseId: 'curl',
      type: SetType.working,
      index: 0,
    );
    expect((await workouts.find(workout.id))!.exercises, isEmpty);
  });

  test('marks a workout done and open again', () async {
    final workout = await workouts.start(at: DateTime.utc(2026, 1, 5, 10));
    await workouts.setCompleted(workout.id, DateTime.utc(2026, 1, 5, 11));
    expect(
      (await workouts.find(workout.id))!.completedAt,
      DateTime.utc(2026, 1, 5, 11),
    );
    await workouts.setCompleted(workout.id, null);
    expect((await workouts.find(workout.id))!.completedAt, isNull);
  });

  group('previous performance', () {
    setUp(
      () => workouts.saveAll([
        _workout('w1', 5, weight: 50),
        _workout('w2', 8, weight: 55),
        _workout('w3', 12, weight: 60),
      ]),
    );

    test('is the last workout before the moment asked', () async {
      final previous = await workouts.previousPerformances({
        'press',
        'squat',
      }, before: DateTime.utc(2026, 1, 12, 10));
      expect(previous.keys, ['press']);
      final press = previous['press']!;
      expect(press.at, DateTime.utc(2026, 1, 8, 10));
      expect(press.position!.weekNumber, 2);
      expect([for (final set in press.sets) set.weight], [20, 55, 55]);
    });

    test('leaves out the workout being edited', () async {
      final previous = await workouts.previousPerformances(
        {'press'},
        before: DateTime.utc(2026, 2),
        exceptWorkoutId: 'w3',
      );
      expect(previous['press']!.sets.last.weight, 55);
    });
  });

  test('finds the workout in progress, of a program day or free', () async {
    final db = testDatabase();
    addTearDown(db.close);
    final workouts = WorkoutRepository(db, newId: countingIds());
    final since = DateTime.utc(2026, 12, 9, 6);
    expect(await workouts.latestOpenWorkoutId(since: since), isNull);
    await workouts.start(at: DateTime.utc(2026, 12, 8, 18));
    final day = await workouts.start(
      position: _position,
      at: DateTime.utc(2026, 12, 9, 17),
    );
    final free = await workouts.start(at: DateTime.utc(2026, 12, 9, 16));
    expect(await workouts.latestOpenWorkoutId(since: since), day.id);
    await workouts.setCompleted(day.id, DateTime.utc(2026, 12, 9, 18));
    expect(await workouts.latestOpenWorkoutId(since: since), free.id);
  });
}
