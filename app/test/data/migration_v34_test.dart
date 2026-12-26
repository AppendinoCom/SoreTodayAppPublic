import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/workout_repository.dart';

import '../support/schema_v33.dart';

/// Schema 34: a workout can be paused; its time leaves the pauses out.
void main() {
  setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  late AppDatabase db;
  final start = DateTime.utc(2026, 12, 20, 8);

  setUp(
    () => db = databaseOfSchema33(
      rows: [
        "INSERT INTO workouts (id, started_at, note) VALUES ('w', "
            "'2026-12-20T08:00:00.000Z', 'Kept')",
      ],
    ),
  );
  tearDown(() => db.close());

  Future<WorkoutRow> row() => db.select(db.workouts).getSingle();

  test('an old workout comes over unpaused, its note kept', () async {
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), db.schemaVersion);
    final workout = await row();
    expect(workout.pausedSeconds, 0);
    expect(workout.pausedAt, isNull);
    expect(workout.note, 'Kept');
  });

  test(
    'pauses add up, are sent, and a second pause waits for a resume',
    () async {
      await db.customStatement('DELETE FROM sync_outbox');
      final workouts = WorkoutRepository(db);
      await workouts.pause('w', start.add(const Duration(minutes: 10)));
      await workouts.pause('w', start.add(const Duration(minutes: 12)));
      expect((await row()).pausedAt, start.add(const Duration(minutes: 10)));
      await workouts.resume('w', start.add(const Duration(minutes: 15)));
      await workouts.pause('w', start.add(const Duration(minutes: 30)));
      await workouts.resume('w', start.add(const Duration(minutes: 31)));
      expect((await row()).pausedSeconds, 6 * 60);
      expect((await row()).pausedAt, isNull);
      final sent = await db
          .customSelect('SELECT DISTINCT collection, row_id FROM sync_outbox')
          .get();
      expect(
        sent.map(
          (r) => (r.read<String>('collection'), r.read<String>('row_id')),
        ),
        [('workouts', 'w')],
      );
    },
  );

  test('finishing a paused workout ends the pause there', () async {
    final workouts = WorkoutRepository(db);
    await workouts.pause('w', start.add(const Duration(minutes: 40)));
    await workouts.setCompleted('w', start.add(const Duration(minutes: 50)));
    final workout = await row();
    expect(workout.pausedSeconds, 10 * 60);
    expect(workout.pausedAt, isNull);
    expect(workout.completedAt, start.add(const Duration(minutes: 50)));
    await workouts.pause('w', start.add(const Duration(minutes: 55)));
    expect((await row()).pausedAt, isNull);
  });

  test('times set by hand leave no pause in the workout', () async {
    final workouts = WorkoutRepository(db);
    await workouts.pause('w', start.add(const Duration(minutes: 5)));
    await workouts.setTimes(
      'w',
      startedAt: start,
      duration: const Duration(minutes: 45),
    );
    final workout = await row();
    expect((workout.pausedSeconds, workout.pausedAt), (0, null));
  });
}
