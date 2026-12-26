import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/cardio_route_repository.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/export_service.dart';
import 'package:soretoday/data/gym_repository.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/cardio/gps/gps_prefs.dart';
import 'package:soretoday/domain/cardio/gps/gps_route.dart';
import 'package:soretoday/domain/export/backup_codec.dart';

import '../support/test_database.dart';

final _at = DateTime.utc(2026, 12, 8, 9);

ExportService _exportOf(AppDatabase db) => ExportService(
  db,
  ExerciseRepository(db),
  ProgramRepository(db),
  WorkoutRepository(db),
  SettingsRepository(db),
  RoutineRepository(db),
  GymRepository(db),
);

final _route = GpsRoute([
  [
    for (var i = 0; i < 4; i++)
      TrackPoint(
        latitude: 47.5 + i / 10000,
        longitude: 19,
        meters: i * 11.1,
        seconds: i * 4.0,
        time: DateTime.utc(2026, 12, 8, 7, 0, i * 4),
        altitude: 120.0 + i,
      ),
  ],
]);

/// Routes stay out of a backup unless the lifter asks for them.
void main() {
  late AppDatabase db;

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = testDatabase();
    await db.customStatement(
      'INSERT INTO workouts (id, started_at, completed_at) VALUES '
      "('w', '2026-12-08T07:00:00.000Z', '2026-12-08T08:00:00.000Z')",
    );
    await CardioRouteRepository(db).save('w', 'run', _route, _at);
  });
  tearDown(() => db.close());

  test('left out by default: only the summaries go', () async {
    final backup = await _exportOf(db).snapshot(at: _at);
    expect(backup.routes, isEmpty);
    expect(encodeBackup(backup), isNot(contains('"routes"')));
  });

  test('in it when asked for, and back from it', () async {
    await SettingsRepository(db)
        .put(GpsPrefs.key, const GpsPrefs(routesInBackup: true).toJson());
    final backup = decodeBackup(
      encodeBackup(await _exportOf(db).snapshot(at: _at)),
    );
    expect(backup.routes.single.route.points, hasLength(4));

    await CardioRouteRepository(db).deleteAll();
    await _exportOf(db).restore(backup);
    final back = await CardioRouteRepository(db).all();
    expect(back.single.exerciseId, 'run');
    expect(back.single.route.points.last.altitude, closeTo(123, 0.05));
  });
}
