import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/cardio_route_repository.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/domain/cardio/gps/gps_route.dart';

import '../support/schema_v18.dart';
import '../support/schema_v19.dart';

GpsRoute _route() => GpsRoute([
  [
    for (var i = 0; i < 5; i++)
      TrackPoint(
        latitude: 47.5 + i / 10000,
        longitude: 19,
        meters: i * 11.1,
        seconds: i * 4.0,
        time: DateTime.utc(2026, 12, 1, 9, 0, i * 4),
      ),
  ],
]);

const _rows = [
  'INSERT INTO workouts (id, started_at, completed_at) VALUES '
      "('w', '2026-12-01T09:00:00.000Z', '2026-12-01T10:00:00.000Z')",
  'INSERT INTO workout_exercises (id, workout_id, position, '
      "exercise_id) VALUES ('we', 'w', 0, 'run')",
  'INSERT INTO logged_sets (id, workout_exercise_id, type, set_index, '
      "seconds, meters, logged_at) VALUES ('s', 'we', 'working', 0, "
      "1800, 5000, '2026-12-01T09:30:00.000Z')",
  'DELETE FROM sync_outbox',
];

/// Schema 20: GPS routes get a table of their own (device only), and
/// nothing else changes. Run from 19, and from 18 through folders (19).
void main() {
  setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  for (final (from, open) in [
    (19, () => databaseOfSchema19(rows: _rows)),
    (18, () => databaseOfSchema18(rows: _rows)),
  ]) {
    group('from $from', () => _upgrade(open));
  }
}

void _upgrade(AppDatabase Function() open) {
  late AppDatabase db;

  setUp(() => db = open());
  tearDown(() => db.close());

  test('comes to the current schema', () async {
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), db.schemaVersion);
    expect(db.schemaVersion, greaterThanOrEqualTo(20));
  });

  test(
    '20: a route is kept for a workout, never sent, and goes with it',
    () async {
      final routes = CardioRouteRepository(db);
      await routes.save('w', 'run', _route(), DateTime.utc(2026, 12, 1, 10));
      final kept = (await routes.ofWorkout('w'))['run']!;
      expect(kept.points, hasLength(5));
      expect(kept.meters, closeTo(44.4, 0.05));
      final sent = await db
          .customSelect(
            "SELECT * FROM sync_outbox WHERE collection LIKE '%route%'",
          )
          .get();
      expect(sent, isEmpty);

      await db.customStatement("DELETE FROM workouts WHERE id = 'w'");
      expect(await routes.all(), isEmpty);
    },
  );

  test('the training log is untouched', () async {
    final row = await db
        .customSelect('SELECT seconds, meters FROM logged_sets')
        .getSingle();
    expect(row.read<int>('seconds'), 1800);
    expect(row.read<double>('meters'), 5000);
  });
}
