import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/body_weight_repository.dart';
import 'package:soretoday/data/csv_export_service.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/body_weight/body_weight.dart';
import 'package:soretoday/domain/export/csv_export.dart';
import 'package:soretoday/domain/import/foreign_history.dart';
import 'package:soretoday/domain/import/foreign_reader.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

import '../domain/export/csv_samples.dart';
import '../support/test_database.dart';

final _at = DateTime(2026, 12, 8, 9);

void main() {
  late AppDatabase db;
  late Directory directory;
  late CsvExportService service;

  setUp(() {
    db = testDatabase();
    directory = Directory.systemTemp.createTempSync('csv-export-test');
    final exercises = ExerciseRepository(db);
    service = CsvExportService(db, exercises, SettingsRepository(db));
  });

  tearDown(() async {
    await db.close();
    directory.deleteSync(recursive: true);
  });

  Future<void> logHistory() async {
    await ExerciseRepository(db).saveAll([
      for (final MapEntry(:key, :value) in csvNames.entries)
        Exercise(id: key, name: value, isCustom: true),
    ]);
    await WorkoutRepository(db).saveAll(csvWorkouts);
    await ExerciseRepository(db).saveNotes(csvNotes);
  }

  test('nothing logged gives no file', () async {
    expect(await service.writeExport(directory, at: _at), isNull);
  });

  test('workouts alone are shared as one CSV file', () async {
    await logHistory();
    final file = (await service.writeExport(directory, at: _at))!;
    expect(file.path, endsWith('/workouts.csv'));
    final text = utf8.decode(file.readAsBytesSync());
    final history = readForeignHistory(ForeignFormat.soreToday, text);
    expect(history.workouts, hasLength(2));
    expect(history.workouts.fold(0, (n, w) => n + w.setCount), 11);
    expect(
      history.workouts.first.exercises.first.note,
      'Elbows in, "slow" down\nnext time: 85',
    );
  });

  test('several files go in one zip, in the lifter\'s unit', () async {
    await logHistory();
    await SettingsRepository(db).put(AppPrefs.keyWeightUnit, 'lb');
    await BodyWeightRepository(db)
        .save(WeighIn(id: 'b', day: CalendarDay(2026, 12, 1), kilograms: 80));
    final file = (await service.writeExport(directory, at: _at))!;
    expect(file.path, endsWith('/sore_today_csv_2026-12-08.zip'));
    final archive = ZipDecoder().decodeBytes(file.readAsBytesSync());
    String text(String name) => utf8.decode(archive.findFile(name)!.content);
    expect(archive.files.map((f) => f.name), [
      workoutsFileName,
      bodyWeightFileName,
    ]);
    expect(text(bodyWeightFileName), contains('2026-12-01,176.4,lb'));
    final history = readForeignHistory(
      ForeignFormat.soreToday,
      text(workoutsFileName),
    );
    expect(history.weightUnit, ForeignWeightUnit.lb);
    expect(
      history.workouts.first.exercises.first.sets[1].weightKg,
      closeTo(82.5, 0.05),
    );
  });

  test('one file is packed as it is', () {
    final bundle = bundleCsv([const CsvFile('a.csv', 'ä')], _at)!;
    expect(bundle.name, 'a.csv');
    expect(utf8.decode(bundle.bytes), 'ä');
    expect(bundleCsv(const [], _at), isNull);
  });
}
