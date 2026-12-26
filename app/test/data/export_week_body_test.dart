import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/body_weight_repository.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/export_service.dart';
import 'package:soretoday/data/gym_repository.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/week_plan_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/body_weight/body_weight.dart';
import 'package:soretoday/domain/export/backup_codec.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_plan/week_plan.dart';

import '../support/test_database.dart';

/// Saturday 5 December 2026, in the week of Monday 30 November.
final _now = DateTime(2026, 12, 5, 9);

ExportService _exportOf(AppDatabase db) => ExportService(
  db,
  ExerciseRepository(db),
  ProgramRepository(db),
  WorkoutRepository(db),
  SettingsRepository(db),
  RoutineRepository(db),
  GymRepository(db),
);

Future<void> _fill(AppDatabase db) async {
  final weeks = WeekPlanRepository(db);
  await weeks.savePlan(const WeekPlan({1: 'push', 3: 'pull', 5: 'legs'}));
  // Last week's move is over; this week's still counts.
  await weeks.restore(const WeekPlan(), [
    DayMove(
      from: CalendarDay(2026, 11, 23),
      to: CalendarDay(2026, 11, 24),
      movedAt: DateTime.utc(2026, 11, 23),
    ),
    DayMove(
      from: CalendarDay(2026, 12, 4),
      to: CalendarDay(2026, 12, 6),
      movedAt: DateTime.utc(2026, 12, 4, 7),
    ),
  ]);
  final weights = BodyWeightRepository(db);
  await weights.save(
    WeighIn(id: 'b1', day: CalendarDay(2026, 11, 28), kilograms: 82.4),
  );
  await weights.save(
    WeighIn(id: 'b2', day: CalendarDay(2026, 12, 5), kilograms: 81.9),
  );
  await SettingsRepository(db).put(AppPrefs.keyBodyWeightGoal, 78);
  await SettingsRepository(db).put(AppPrefs.keyWorkoutReminder, true);
}

void main() {
  late AppDatabase db;

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = testDatabase();
    await _fill(db);
  });
  tearDown(() => db.close());

  test(
    'the week, its current moves and weigh-ins travel with a backup',
    () async {
      final backup = await _exportOf(db).snapshot(at: _now);
      expect(backup.weekPlan.routineByWeekday, {
        1: 'push',
        3: 'pull',
        5: 'legs',
      });
      expect(backup.dayMoves.single.to, CalendarDay(2026, 12, 6));
      expect([for (final w in backup.weighIns) w.id], ['b1', 'b2']);

      final text = encodeBackup(backup);
      final other = testDatabase();
      addTearDown(other.close);
      await _exportOf(other).restore(decodeBackup(text));
      final weeks = WeekPlanRepository(other);
      expect((await weeks.plan()).routineByWeekday, {
        1: 'push',
        3: 'pull',
        5: 'legs',
      });
      expect((await weeks.moves()).single.from, CalendarDay(2026, 12, 4));
      expect((await BodyWeightRepository(other).latest())?.kilograms, 81.9);
      final prefs = AppPrefs.fromMap(await SettingsRepository(other).all());
      expect((prefs.bodyWeightGoal, prefs.workoutReminder), (78.0, true));
      expect(encodeBackup(await _exportOf(other).snapshot(at: _now)), text);
    },
  );

  test('restoring the same backup twice keeps one of each', () async {
    final service = _exportOf(db);
    final backup = await service.snapshot(at: _now);
    await service.restore(backup);
    await service.restore(backup);
    expect((await BodyWeightRepository(db).all()).length, 2);
    final again = await service.snapshot(at: _now);
    expect(again.dayMoves.length, 1);
  });

  test('a backup from before the week plan restores without it', () async {
    final json =
        jsonDecode(encodeBackup(await _exportOf(db).snapshot(at: _now)))
              as Map<String, Object?>
          ..remove('weekPlan')
          ..remove('dayMoves')
          ..remove('weighIns');
    final other = testDatabase();
    addTearDown(other.close);
    final backup = decodeBackup(jsonEncode(json));
    expect(backup.weekPlan.isEmpty, isTrue);
    await _exportOf(other).restore(backup);
    expect((await WeekPlanRepository(other).plan()).isEmpty, isTrue);
    expect(await WeekPlanRepository(other).moves(), isEmpty);
    expect(await BodyWeightRepository(other).all(), isEmpty);
  });
}
