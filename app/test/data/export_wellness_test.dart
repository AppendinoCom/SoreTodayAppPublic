import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/body_weight_repository.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/export_service.dart';
import 'package:soretoday/data/gym_repository.dart';
import 'package:soretoday/data/health/health_log.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/wellness/check_in_repository.dart';
import 'package:soretoday/data/wellness/wellness_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/body_weight/body_weight.dart';
import 'package:soretoday/domain/cardio/cardio_metrics.dart';
import 'package:soretoday/domain/export/backup_codec.dart';
import 'package:soretoday/domain/health/health_body.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/readiness.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';
import 'package:soretoday/domain/wellness/workout_readiness.dart';

import '../support/test_database.dart';

final _now = DateTime(2026, 12, 15, 9);

ExportService _exportOf(AppDatabase db) => ExportService(
  db,
  ExerciseRepository(db),
  ProgramRepository(db),
  WorkoutRepository(db),
  SettingsRepository(db),
  RoutineRepository(db),
  GymRepository(db),
);

final _night = WellnessDay(
  day: CalendarDay(2026, 12, 15),
  sleep: NightSleep(
    start: DateTime.utc(2026, 12, 14, 22, 24),
    end: DateTime.utc(2026, 12, 15, 6, 14),
    asleepFrom: DateTime.utc(2026, 12, 14, 22, 40),
    asleepTo: DateTime.utc(2026, 12, 15, 6, 10),
    asleepMinutes: 432,
    inBedMinutes: 470,
    awakeMinutes: 38,
    awakenings: 2,
    hasStages: true,
    deepMinutes: 62,
    remMinutes: 95,
    lightMinutes: 275,
    source: 'Watch',
  ),
  hrv: 53,
  hrvKind: HrvKind.sdnn,
  nightHr: 56,
  steps: 8412,
);

final _steps = WellnessDay(day: CalendarDay(2026, 12, 14), steps: 7950);

void main() {
  late AppDatabase db;

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = testDatabase();
    final days = WellnessRepository(db);
    await days.put(_steps, _now);
    await days.put(_night, _now);
  });
  tearDown(() => db.close());

  test('wellness days travel with a backup and come back the same', () async {
    final backup = await _exportOf(db).snapshot(at: _now);
    expect(
      [for (final d in backup.wellnessDays) d.day.toIso()],
      ['2026-12-14', '2026-12-15'],
    );
    final text = encodeBackup(backup);
    expect((jsonDecode(text) as Map)['version'], backupVersion);

    final other = testDatabase();
    addTearDown(other.close);
    await _exportOf(other).restore(decodeBackup(text));
    final restored = await WellnessRepository(other).all();
    expect(
      [for (final d in restored) jsonEncode(d.toJson())],
      [jsonEncode(_steps.toJson()), jsonEncode(_night.toJson())],
    );
    expect(encodeBackup(await _exportOf(other).snapshot(at: _now)), text);
  });

  test('restoring keeps the days the backup does not have', () async {
    final backup = await _exportOf(db).snapshot(at: _now);
    final other = testDatabase();
    addTearDown(other.close);
    final own = WellnessDay(day: CalendarDay(2026, 12, 1), steps: 100);
    await WellnessRepository(other).put(own, _now);
    await _exportOf(other).restore(backup);
    await _exportOf(other).restore(backup);
    expect((await WellnessRepository(other).all()).length, 3);
  });

  test('a backup of version 1 restores with no wellness days', () async {
    final json =
        jsonDecode(encodeBackup(await _exportOf(db).snapshot(at: _now)))
              as Map<String, Object?>
          ..remove('wellnessDays')
          ..['version'] = 1;
    final backup = decodeBackup(jsonEncode(json));
    expect(backup.wellnessDays, isEmpty);
    final other = testDatabase();
    addTearDown(other.close);
    await _exportOf(other).restore(backup);
    expect(await WellnessRepository(other).all(), isEmpty);
  });

  group('the automatic backup, without health data', () {
    const answer = 'readinessPlan.2026-12-15';
    const mark = WorkoutReadiness(
      level: ReadinessEase.lighter,
      band: ReadinessBand.low,
      score: 28,
      patched: ['d1.press'],
    );
    late String workoutId;

    setUp(() async {
      await CheckInRepository(db).save(
        CheckIn(
          day: CalendarDay(2026, 12, 15),
          soreness: 2,
          rested: 4,
          stress: 1,
          answeredAt: _now,
        ),
      );
      await SettingsRepository(db).put(answer, {'choice': 'hold', 'score': 41});
      final workouts = WorkoutRepository(db);
      workoutId = (await workouts.start(at: _now, name: 'Push')).id;
      await workouts.setReadiness(workoutId, mark);
    });

    test('leaves out nights, check-ins and every score', () async {
      final backup = await _exportOf(db).snapshot(at: _now, health: false);
      expect(backup.wellnessDays, isEmpty);
      expect(backup.wellnessCheckIns, isEmpty);
      expect(backup.settings, isNot(contains(answer)));
      final kept = backup.workouts.single.readiness!;
      expect(kept.toJson(), {
        'level': 'lighter',
        'patched': ['d1.press'],
      });
      expect(encodeBackup(backup), isNot(contains('"score"')));
    });

    test('restoring it deletes no health data on the phone', () async {
      final export = _exportOf(db);
      final before = encodeBackup(await export.snapshot(at: _now));
      final backup = await export.snapshot(at: _now, health: false);
      await export.restore(decodeBackup(encodeBackup(backup)));
      expect(encodeBackup(await export.snapshot(at: _now)), before);
      final workout = await WorkoutRepository(db).find(workoutId);
      expect(workout!.readiness!.score, 28);
    });

    group('of what a watch or the health store measured', () {
      const measured = CardioMetrics(
        incline: 2,
        heartRate: 148,
        maxHeartRate: 171,
        zoneSeconds: [60, 300, 900, 500, 40],
        calories: 320,
        effort: 7,
      );
      const heartOnly = CardioMetrics(heartRate: 122, maxHeartRate: 130);

      Workout run(String id, {String? importedFrom}) => Workout(
        id: id,
        startedAt: _now,
        completedAt: _now.add(const Duration(minutes: 35)),
        name: 'Run',
        importedFrom: importedFrom,
        exercises: [
          WorkoutExercise(
            exerciseId: 'run',
            sets: [
              for (final (index, cardio) in [measured, heartOnly].indexed)
                LoggedSet(
                  type: SetType.working,
                  index: index,
                  loggedAt: _now.add(Duration(minutes: 15 * (index + 1))),
                  seconds: 900,
                  meters: 3000,
                  cardio: cardio,
                ),
            ],
          ),
        ],
      );

      setUp(() async {
        await ExerciseRepository(db).saveAll([
          const Exercise(id: 'run', name: 'Run', source: ExerciseSource.own),
        ]);
        await WorkoutRepository(db).saveAll([
          run('own'),
          run('marked', importedFrom: importedFromAppleHealth),
          run('logged'),
        ]);
        // Imported before workouts carried their mark.
        await HealthLog(db)
            .mark(HealthRecordKind.workoutImported, 'logged', _now);
        await BodyWeightRepository(db).restoreAll([
          WeighIn(id: 'typed', day: CalendarDay(2026, 12, 14), kilograms: 81),
          WeighIn(
            id: healthWeighInId('scale'),
            day: CalendarDay(2026, 12, 15),
            kilograms: 80.6,
          ),
        ]);
      });

      test('no heart rate and nothing imported is in it', () async {
        final backup = await _exportOf(db).snapshot(at: _now, health: false);
        expect(backup.workouts.map((w) => w.id), {workoutId, 'own'});
        expect(backup.weighIns.map((w) => w.id), ['typed']);
        final sets = backup.workouts
            .firstWhere((w) => w.id == 'own')
            .exercises
            .single
            .sets;
        expect(sets.map((set) => set.meters), [3000, 3000]);
        expect(sets.first.cardio!.toJson(), {
          'incline': 2,
          'kcal': 320,
          'effort': 7,
        });
        expect(sets.last.cardio, isNull);
        expect(
          encodeBackup(backup),
          isNot(matches(RegExp('"(hr|hrMax|zones|importedFrom)"'))),
        );
      });

      test('the backup made by hand has all of it', () async {
        final backup = await _exportOf(db).snapshot(at: _now);
        expect(backup.workouts.map((w) => w.id).toSet(), {
          workoutId,
          'own',
          'marked',
          'logged',
        });
        expect(backup.weighIns, hasLength(2));
        for (final id in ['own', 'marked', 'logged']) {
          final workout = backup.workouts.firstWhere((w) => w.id == id);
          expect(
            [for (final set in workout.exercises.single.sets) set.cardio],
            [measured, heartOnly],
          );
        }
      });

      test('restoring it takes nothing from the phone', () async {
        final export = _exportOf(db);
        final before = encodeBackup(await export.snapshot(at: _now));
        final backup = decodeBackup(
          encodeBackup(await export.snapshot(at: _now, health: false)),
        );
        await export.restore(backup);
        await export.restore(backup);
        expect(encodeBackup(await export.snapshot(at: _now)), before);
      });

      test('a heart rate the backup has wins over the phone’s', () async {
        final export = _exportOf(db);
        final whole = await export.snapshot(at: _now);
        await WorkoutRepository(
          db,
        ).updateCardioMetrics('own', (_) => const CardioMetrics(heartRate: 99));
        await export.restore(whole);
        final own = await WorkoutRepository(db).find('own');
        expect(own!.exercises.single.sets.first.cardio, measured);
      });

      test('a set logged at another time gets no heart rate', () async {
        final export = _exportOf(db);
        final backup = await export.snapshot(at: _now, health: false);
        await WorkoutRepository(db).saveAll([
          Workout(
            id: 'own',
            startedAt: _now,
            exercises: [
              WorkoutExercise(
                exerciseId: 'run',
                sets: [
                  LoggedSet(
                    type: SetType.working,
                    index: 0,
                    loggedAt: _now.add(const Duration(minutes: 3)),
                    seconds: 60,
                    cardio: heartOnly,
                  ),
                ],
              ),
            ],
          ),
        ]);
        await export.restore(backup);
        final own = await WorkoutRepository(db).find('own');
        expect(own!.exercises.single.sets.first.cardio!.heartRate, isNull);
      });
    });
  });
}
