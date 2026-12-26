import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/body_measurement_repository.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/gym_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/body/measurement.dart';
import 'package:soretoday/domain/gym/equipment_catalogue.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

import '../support/schema_v13.dart';

/// A device on schema 13 (the release before wave 6) upgrades through
/// every step: 14 gym weights and catalogue ids, 15 nothing (the training
/// profile lives in the settings), 16 cardio details on logged sets, 17
/// body measurements, progress photos and the health log, 18 a workout's
/// own exercise order.
void main() {
  late AppDatabase db;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = databaseOfSchema13(
      rows: [
        'INSERT INTO gyms (id, name, equipment, position) VALUES '
            "('home', 'Home', '[\"barbell\",\"dumbbell\"]', 0)",
        'INSERT INTO workouts (id, started_at, completed_at) VALUES '
            "('w', '2026-12-01T09:00:00.000Z', '2026-12-01T10:00:00.000Z')",
        'INSERT INTO workout_exercises (id, workout_id, position, '
            "exercise_id) VALUES ('we', 'w', 0, 'run')",
        'INSERT INTO logged_sets (id, workout_exercise_id, type, set_index, '
            "seconds, meters, logged_at) VALUES ('s', 'we', 'working', 0, "
            "1800, 5000, '2026-12-01T09:30:00.000Z')",
        // What was sent before the upgrade is not this test's question.
        'DELETE FROM sync_outbox',
      ],
    );
  });
  tearDown(() => db.close());

  Future<List<String>> outbox(String collection) async => [
    for (final row
        in await db
            .customSelect(
              'SELECT row_id FROM sync_outbox WHERE collection = ?',
              variables: [Variable(collection)],
            )
            .get())
      row.read<String>('row_id'),
  ];

  test('comes to the current schema', () async {
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), db.schemaVersion);
    expect(db.schemaVersion, greaterThanOrEqualTo(18));
  });

  test('14: a gym gets catalogue ids, no weights yet, and is sent', () async {
    final gym = (await GymRepository(db).all()).single;
    expect(gym.equipment, containsAll([GymItem.barbell, GymItem.squatRack]));
    expect(gym.equipment.every(isCatalogueItem), isTrue);
    expect(gym.weights.isUnsaid, isTrue);
    expect(await outbox('gyms'), ['home']);
  });

  test(
    '16: logged sets keep their values and can hold cardio details',
    () async {
      final row = await db
          .customSelect('SELECT seconds, meters, cardio FROM logged_sets')
          .getSingle();
      expect(row.read<int>('seconds'), 1800);
      expect(row.read<double>('meters'), 5000);
      expect(row.readNullable<String>('cardio'), isNull);
      await db.customStatement(
        "UPDATE logged_sets SET cardio = '{\"incline\":2}' WHERE id = 's'",
      );
      expect(await outbox('logged_sets'), ['s']);
    },
  );

  test('17: a measurement is kept and logged for the sync', () async {
    await BodyMeasurementRepository(db).save(
      Measurement(
        id: 'm',
        day: CalendarDay(2026, 12, 8),
        kind: MeasurementKind.waist,
        value: 84,
      ),
    );
    expect((await BodyMeasurementRepository(db).all()).single.value, 84);
    expect(await outbox('body_measurements'), isNotEmpty);
    expect(await db.select(db.progressPhotos).get(), isEmpty);
    expect(await db.select(db.healthRecords).get(), isEmpty);
  });

  test('18: a workout has no own order until one is set', () async {
    final workouts = WorkoutRepository(db);
    expect((await workouts.find('w'))!.exerciseOrder, isNull);
    await workouts.setExerciseOrder('w', ['/run']);
    expect((await workouts.find('w'))!.exerciseOrder, ['/run']);
    expect((await workouts.find('w'))!.exercises.single.sets, hasLength(1));
  });
}
