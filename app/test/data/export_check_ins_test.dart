import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/csv_export_service.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/export_service.dart';
import 'package:soretoday/data/gym_repository.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/wellness/check_in_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/export/backup_codec.dart';
import 'package:soretoday/domain/export/csv_export.dart';
import 'package:soretoday/domain/export/wellness_csv.dart';
import 'package:soretoday/domain/import/csv_table.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/check_in.dart';

import '../support/test_database.dart';

final _now = DateTime(2026, 12, 16, 9);

ExportService _exportOf(AppDatabase db) => ExportService(
  db,
  ExerciseRepository(db),
  ProgramRepository(db),
  WorkoutRepository(db),
  SettingsRepository(db),
  RoutineRepository(db),
  GymRepository(db),
);

final _logged = CheckIn(
  day: CalendarDay(2026, 12, 16),
  soreness: 2,
  rested: 4,
  stress: 2,
  answeredAt: DateTime.utc(2026, 12, 16, 6, 20),
  bedtime: const ClockTime(23, 0),
  wakeTime: const ClockTime(6, 0),
  sleepQuality: 4,
  restingHr: 54,
  hrv: 52,
);

final _plain = CheckIn(
  day: CalendarDay(2026, 12, 15),
  soreness: 3,
  rested: 3,
  stress: 4,
  answeredAt: DateTime.utc(2026, 12, 15, 7),
);

void main() {
  late AppDatabase db;

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = testDatabase();
    final checkIns = CheckInRepository(db);
    await checkIns.save(_logged);
    await checkIns.save(_plain);
  });
  tearDown(() => db.close());

  test('check-ins travel with a backup and come back the same', () async {
    final backup = await _exportOf(db).snapshot(at: _now);
    expect(backup.wellnessCheckIns.length, 2);
    final text = encodeBackup(backup);
    expect((jsonDecode(text) as Map)['version'], 3);

    final other = testDatabase();
    addTearDown(other.close);
    await _exportOf(other).restore(decodeBackup(text));
    final restored = await CheckInRepository(other).all();
    expect(
      [for (final c in restored) jsonEncode(c.toJson())],
      [jsonEncode(_plain.toJson()), jsonEncode(_logged.toJson())],
    );
    expect(encodeBackup(await _exportOf(other).snapshot(at: _now)), text);
  });

  test('restoring overwrites the same day and keeps the others', () async {
    final backup = await _exportOf(db).snapshot(at: _now);
    final other = testDatabase();
    addTearDown(other.close);
    final own = CheckInRepository(other);
    await own.save(
      CheckIn(
        day: CalendarDay(2026, 12, 16),
        soreness: 5,
        rested: 1,
        stress: 5,
        answeredAt: DateTime.utc(2026, 12, 16, 8),
      ),
    );
    await own.save(
      CheckIn(
        day: CalendarDay(2026, 12, 1),
        soreness: 1,
        rested: 5,
        stress: 1,
        answeredAt: DateTime.utc(2026, 12, 1, 8),
      ),
    );
    await _exportOf(other).restore(backup);
    final all = await own.all();
    expect(all.length, 3);
    expect((await own.forDay(CalendarDay(2026, 12, 16)))!.soreness, 2);
  });

  test('a backup of version 2 restores with no check-ins', () async {
    final json =
        jsonDecode(encodeBackup(await _exportOf(db).snapshot(at: _now)))
              as Map<String, Object?>
          ..remove('wellnessCheckIns')
          ..['version'] = 2;
    final backup = decodeBackup(jsonEncode(json));
    expect(backup.wellnessCheckIns, isEmpty);
    final other = testDatabase();
    addTearDown(other.close);
    await _exportOf(other).restore(backup);
    expect(await CheckInRepository(other).all(), isEmpty);
  });

  test('a check-in in the file without its answers is left out', () async {
    final json = jsonDecode(
      encodeBackup(await _exportOf(db).snapshot(at: _now)),
    ) as Map<String, Object?>;
    (json['wellnessCheckIns']! as List<Object?>).add({
      'day': '2026-12-10',
      'soreness': 2,
    });
    final backup = decodeBackup(jsonEncode(json));
    expect(backup.wellnessCheckIns.length, 2);
  });

  test('wellness.csv has a row for each day with a check-in only', () async {
    final input = await CsvExportService(
      db,
      ExerciseRepository(db),
      SettingsRepository(db),
    ).read();
    final file = buildCsvExport(input)
        .firstWhere((f) => f.name == wellnessFileName);
    final table = CsvTable.parse(file.text);
    Map<String, String> row(int index) => {
      for (final name in WellnessColumns.all)
        name: table.rows[index][table.header.indexOf(name)],
    };
    expect(table.rows.length, 2);
    expect(row(0), containsPair('date', '2026-12-15'));
    expect(row(0), containsPair('checkin_stress', '4'));
    expect(row(0), containsPair('checkin_bedtime', ''));
    expect(row(0), containsPair('asleep_min', ''));
    expect(row(1), containsPair('checkin_soreness', '2'));
    expect(row(1), containsPair('checkin_rested', '4'));
    expect(row(1), containsPair('checkin_bedtime', '23:00'));
    expect(row(1), containsPair('checkin_wake_time', '06:00'));
    expect(row(1), containsPair('checkin_sleep_quality', '4'));
    expect(row(1), containsPair('checkin_resting_hr_bpm', '54'));
    expect(row(1), containsPair('checkin_hrv_ms', '52'));
  });
}
