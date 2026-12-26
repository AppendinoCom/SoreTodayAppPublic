import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/export/csv_export.dart';
import '../domain/export/csv_format.dart';
import '../domain/settings/app_prefs.dart';
import '../domain/wellness/load_points.dart';
import '../domain/wellness/readiness_day.dart';
import '../domain/wellness/sleep_day.dart';
import '../domain/wellness/strain.dart';
import 'body_measurement_repository.dart';
import 'body_weight_repository.dart';
import 'db/app_database.dart';
import 'exercise_repository.dart';
import 'history_repository.dart';
import 'providers.dart';
import 'settings_repository.dart';
import 'wellness/check_in_repository.dart';
import 'wellness/wellness_repository.dart';

final csvExportServiceProvider = Provider(
  (ref) => CsvExportService(
    ref.watch(databaseProvider),
    ref.watch(exerciseRepositoryProvider),
    ref.watch(settingsRepositoryProvider),
  ),
);

/// What the export hands to the share sheet: one CSV file, or a zip of
/// several.
class CsvBundle {
  const CsvBundle(this.name, this.bytes);

  final String name;
  final Uint8List bytes;
}

/// Writes the lifter's workouts, weigh-ins, measurements and wellness days
/// as CSV files
/// a spreadsheet opens and this app's importer reads back
/// (`docs/CSV_EXPORT.md`).
class CsvExportService {
  CsvExportService(this._db, this._exercises, this._settings);

  final AppDatabase _db;
  final ExerciseRepository _exercises;
  final SettingsRepository _settings;

  /// Everything the files are made of, read in one transaction.
  Future<CsvExportInput> read() => _db.transaction(() async {
    final history = HistoryRepository(_db);
    final workouts = (await history.workouts()).reversed.toList();
    final prefs = AppPrefs.fromMap(await _settings.all());
    final exercises = await _exercises.all();
    final used = {
      for (final workout in workouts)
        for (final exercise in workout.exercises) exercise.exerciseId,
    };
    final wellnessDays = await WellnessRepository(_db).all();
    final checkIns = await CheckInRepository(_db).all();
    final loads = dayLoadsOf(workouts, exercises);
    final days = {
      for (final d in wellnessDays) d.day,
      for (final c in checkIns) c.day,
    };
    final sleep = SleepInputs(
      days: {for (final d in wellnessDays) d.day: d},
      checkIns: {for (final c in checkIns) c.day: c},
      loadPoints: (day) => loads[day]?.total ?? 0,
      goal: prefs.wellness.sleepGoalMinutes,
      birthYear: prefs.birthYear,
    );
    final readiness = ReadinessHistory(sleep: sleep, loads: loads);
    return CsvExportInput(
      workouts: workouts,
      exerciseNames: {for (final id in used) id: exercises[id]?.name ?? id},
      programs: await history.programs(),
      notes: used.isEmpty ? const [] : await _exercises.notesOf(used),
      weighIns: await BodyWeightRepository(_db).all(),
      measurements: await BodyMeasurementRepository(_db).all(),
      wellnessDays: wellnessDays,
      wellnessStrain: {
        for (final day in days) day: dayStrainOf(loads, day).shown,
      },
      wellnessSleep: {
        for (final day in days) day: ?readiness.sleepOn(day).score,
      },
      wellnessReadiness: {for (final day in days) day: ?readiness.scoreOn(day)},
      wellnessCheckIns: checkIns,
      wellnessAnswers: {
        for (final day in days)
          day: ?prefs.wellness.planAnswers.on(day)?.choice,
      },
      weightUnit: prefs.weightUnit,
      distanceUnit: prefs.distanceUnit,
    );
  });

  /// Writes the export into [directory] and returns the file; `null` when
  /// there is nothing to export. The files are made on another isolate, so
  /// a long history does not stop the screen.
  Future<File?> writeExport(Directory directory, {required DateTime at}) async {
    final input = await read();
    final bundle = await _bundleElsewhere(input, at);
    if (bundle == null) return null;
    final file = File('${directory.path}/${bundle.name}');
    return file.writeAsBytes(bundle.bytes, flush: true);
  }
}

/// Writes and packs the files on another isolate. A top-level function,
/// so the closure carries nothing but [input] and [at].
Future<CsvBundle?> _bundleElsewhere(CsvExportInput input, DateTime at) =>
    Isolate.run(() => bundleCsv(buildCsvExport(input), at));

/// One file as it is, several in one zip named for the day of [at];
/// `null` for none.
CsvBundle? bundleCsv(List<CsvFile> files, DateTime at) {
  if (files.isEmpty) return null;
  if (files.length == 1) {
    final file = files.single;
    return CsvBundle(file.name, _utf8(file.text));
  }
  final archive = Archive();
  for (final file in files) {
    archive.add(ArchiveFile.bytes(file.name, _utf8(file.text)));
  }
  return CsvBundle(
    'sore_today_csv_${csvDay(at.toLocal())}.zip',
    ZipEncoder().encodeBytes(archive),
  );
}

Uint8List _utf8(String text) => utf8.encode(text);
