import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/export_service.dart';
import 'package:soretoday/data/gym_repository.dart';
import 'package:soretoday/data/planned_session_repository.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/export/backup_codec.dart';
import 'package:soretoday/domain/generator/workout_focus.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';

import '../support/schema_v22.dart';
import '../support/test_database.dart';

/// Wednesday 9 December 2026, in the week of Monday 7 December.
final _wednesday = CalendarDay(2026, 12, 9);

PlannedSession _lift(String id, CalendarDay day) => PlannedSession(
  id: id,
  day: day,
  kind: PlannedKind.strength,
  minutes: 60,
  reason: PlanReason.splitRotation,
  strength: const StrengthPlan(
    source: StrengthSource.smart,
    focus: WorkoutFocus.upper,
  ),
);

PlannedSession _run(String id, CalendarDay day) => PlannedSession(
  id: id,
  day: day,
  kind: PlannedKind.cardio,
  order: 1,
  minutes: 30,
  reason: PlanReason.zone2Base,
  cardio: const CardioItem(
    type: CardioSessionType.easy,
    modality: CardioModality.bike,
    zone: 2,
  ),
);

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
  setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  group('schema 23 from 22', () {
    late AppDatabase db;
    setUp(() => db = databaseOfSchema22());
    tearDown(() => db.close());

    test('adds the planned items, synced from the first one', () async {
      final version = await db.customSelect('PRAGMA user_version').getSingle();
      expect(version.read<int>('user_version'), db.schemaVersion);
      expect(db.schemaVersion, greaterThanOrEqualTo(23));
      final repository = PlannedSessionRepository(db);
      expect(await repository.week(_wednesday), isEmpty);
      await repository.save(_lift('a', _wednesday));
      final sent = await db
          .customSelect(
            'SELECT row_id FROM sync_outbox '
            "WHERE collection = 'planned_sessions'",
          )
          .get();
      expect([for (final row in sent) row.read<String>('row_id')], ['a']);
    });
  });

  group('the repository', () {
    late AppDatabase db;
    late PlannedSessionRepository repository;
    setUp(() {
      db = testDatabase();
      repository = PlannedSessionRepository(db);
    });
    tearDown(() => db.close());

    test('an item comes back as it was kept', () async {
      final run = _run('r', _wednesday);
      await repository.save(run);
      final back = (await repository.week(_wednesday.addDays(3))).single;
      expect(back.toDocument(), run.toDocument());
      expect((back.kind, back.order, back.day), (run.kind, 1, _wednesday));
    });

    test('replacing from a day keeps the days before it', () async {
      final monday = _wednesday.addDays(-2);
      await repository.save(_lift('past', monday));
      await repository.save(_lift('old', _wednesday));
      await repository.replaceFrom(_wednesday, [
        _run('new', _wednesday.addDays(1)),
      ]);
      final ids = [for (final s in await repository.week(_wednesday)) s.id];
      expect(ids, ['past', 'new']);
    });

    test('a deleted item is gone', () async {
      await repository.save(_lift('a', _wednesday));
      await repository.delete('a');
      expect(await repository.week(_wednesday), isEmpty);
    });
  });

  group('a backup', () {
    late AppDatabase db;
    setUp(() async {
      db = testDatabase();
      final repository = PlannedSessionRepository(db);
      await repository.save(_lift('a', _wednesday));
      await repository.save(_run('b', _wednesday.addDays(2)));
    });
    tearDown(() => db.close());

    test('carries the planned week and restores it', () async {
      final backup = await _exportOf(db).snapshot(at: DateTime(2026, 12, 9, 9));
      expect([
        for (final p in backup.plannedSessions) p.id,
      ], unorderedEquals(['a', 'b']));
      final other = testDatabase();
      addTearDown(other.close);
      await _exportOf(other).restore(decodeBackup(encodeBackup(backup)));
      final week = await PlannedSessionRepository(other).week(_wednesday);
      expect([for (final s in week) s.id], ['a', 'b']);
      expect(week.last.cardio?.modality, CardioModality.bike);
    });

    test('from before the planner restores without it', () async {
      final json = jsonDecode(
        encodeBackup(
          await _exportOf(db).snapshot(at: DateTime(2026, 12, 9, 9)),
        ),
      ) as Map<String, Object?>..remove('plannedSessions');
      final backup = decodeBackup(jsonEncode(json));
      expect(backup.plannedSessions, isEmpty);
      final other = testDatabase();
      addTearDown(other.close);
      await _exportOf(other).restore(backup);
      expect(await PlannedSessionRepository(other).week(_wednesday), isEmpty);
    });
  });
}
