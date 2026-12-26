import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/export_service.dart';
import 'package:soretoday/data/gym_repository.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/export/backup_codec.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/readiness.dart';
import 'package:soretoday/domain/wellness/readiness_answer.dart';
import 'package:soretoday/domain/wellness/workout_readiness.dart';

import '../support/test_database.dart';

// Made-up values only (READINESS_PLAN.md §11.8: both travel in the backup).
final _now = DateTime(2026, 12, 16, 9);
final _key = ReadinessAnswers.settingsKeyOf(CalendarDay(2026, 12, 15));
const _answer = {
  'level': 'lighter',
  'choice': 'lighter',
  'band': 'low',
  'score': 26,
  'confidence': 'full',
  'applied': true,
  'at': '2026-12-15T07:42:00.000Z',
};

ExportService _exportOf(AppDatabase db) => ExportService(
  db,
  ExerciseRepository(db),
  ProgramRepository(db),
  WorkoutRepository(db),
  SettingsRepository(db),
  RoutineRepository(db),
  GymRepository(db),
);

void main() {
  test('the day\'s answer and the workout\'s mark come back from a '
      'backup', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final db = testDatabase();
    addTearDown(db.close);
    await SettingsRepository(db).put(_key, _answer);
    await WorkoutRepository(db).saveAll([
      Workout(
        id: 'w1',
        startedAt: DateTime.utc(2026, 12, 15, 17),
        completedAt: DateTime.utc(2026, 12, 15, 18),
        readiness: const WorkoutReadiness(
          level: ReadinessEase.lighter,
          band: ReadinessBand.low,
          score: 26,
          removed: {
            'slot1': [2],
          },
          patched: ['slot1'],
        ),
      ),
    ]);

    final text = encodeBackup(await _exportOf(db).snapshot(at: _now));
    final other = testDatabase();
    addTearDown(other.close);
    await _exportOf(other).restore(decodeBackup(text));

    expect((await SettingsRepository(other).all())[_key], _answer);
    final [workout] = (await _exportOf(other).snapshot(at: _now)).workouts;
    expect(workout.readiness?.toJson(), {
      'level': 'lighter',
      'band': 'low',
      'score': 26,
      'removed': {
        'slot1': [2],
      },
      'patched': ['slot1'],
    });
  });
}
