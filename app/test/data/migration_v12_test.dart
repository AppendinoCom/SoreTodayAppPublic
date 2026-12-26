import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';

import '../support/schema_v11.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = databaseOfSchema11(
      rows: [
        'INSERT INTO workouts (id, started_at) '
            "VALUES ('w', '2026-12-01T10:00:00.000Z')",
        'INSERT INTO workout_exercises (id, workout_id, position, '
            "exercise_id) VALUES ('w.1', 'w', 0, 'press')",
        'INSERT INTO logged_sets (id, workout_exercise_id, type, set_index, '
            'weight, reps, seconds, rir, logged_at) VALUES '
            "('w.1.1', 'w.1', 'working', 0, 80, 8, NULL, 1, "
            "'2026-12-01T10:05:00.000Z')",
        'INSERT INTO logged_sets (id, workout_exercise_id, type, set_index, '
            'weight, reps, seconds, rir, logged_at) VALUES '
            "('w.1.2', 'w.1', 'hold', 0, NULL, NULL, 40, NULL, "
            "'2026-12-01T10:08:00.000Z')",
      ],
    );
  });
  tearDown(() => db.close());

  test('a database of schema 11 is brought to the current schema', () async {
    final version = await db
        .customSelect('PRAGMA user_version')
        .getSingle()
        .then((row) => row.read<int>('user_version'));
    expect(version, db.schemaVersion);
  });

  test('logged sets survive the upgrade and have no distance', () async {
    final workout = (await WorkoutRepository(db).find('w'))!;
    final sets = workout.exercises.single.sets;
    expect(sets, hasLength(2));
    final working = sets.firstWhere((set) => set.type == SetType.working);
    expect((working.weight, working.reps, working.rir), (80, 8, 1));
    final hold = sets.firstWhere((set) => set.type == SetType.hold);
    expect(hold.seconds, 40);
    expect(sets.map((set) => set.meters), everyElement(isNull));
  });

  test('a set logged after the upgrade keeps its distance', () async {
    final workouts = WorkoutRepository(db);
    await workouts.logSet(
      'w',
      exerciseId: 'run',
      set: LoggedSet(
        type: SetType.working,
        index: 0,
        loggedAt: DateTime.utc(2026, 12, 1, 10, 30),
        seconds: 1530,
        meters: 5200,
      ),
    );
    final run = (await workouts.find('w'))!.exercises
        .firstWhere((exercise) => exercise.exerciseId == 'run');
    expect((run.sets.single.seconds, run.sets.single.meters), (1530, 5200));
  });

  test('an older workout has no order of its own, and can keep one', () async {
    final workouts = WorkoutRepository(db);
    expect((await workouts.find('w'))!.exerciseOrder, isNull);
    await workouts.setExerciseOrder('w', ['s.b', '/press']);
    expect((await workouts.find('w'))!.exerciseOrder, ['s.b', '/press']);
  });
}
