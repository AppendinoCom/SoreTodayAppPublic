import '../body/measurement.dart';

import 'dart:convert';

import '../body_weight/body_weight.dart';
import '../routine_folders/routine_shelf.dart';
import '../gym/gym.dart';
import '../model/exercise.dart';
import '../model/workout.dart';
import '../week_plan/calendar_day.dart';
import '../week_plan/week_plan.dart';
import '../wellness/check_in.dart';
import '../wellness/wellness_day.dart';
import 'app_backup.dart';
import 'route_backup.dart';

/// Marks a file as a backup of this app.
const backupFormat = 'soretoday.backup';

/// Version of the backup file format; raise it when an older app could no
/// longer read what this one writes, or when the file gains a kind of data
/// an older backup lacks. 2 added `wellnessDays`, 3 `wellnessCheckIns`.
const backupVersion = 3;

enum BackupProblem {
  /// Not a backup of this app at all.
  notABackup,

  /// Written by a newer app, in a format this one does not know.
  newerVersion,

  /// A backup, but with something missing or of the wrong kind inside.
  damaged,
}

/// Thrown when a text cannot be read as a backup.
class BackupFormatException implements Exception {
  const BackupFormatException(this.problem);

  final BackupProblem problem;

  @override
  String toString() => 'BackupFormatException(${problem.name})';
}

/// `soretoday-backup-2026-12-05.json`, by the local day of [at].
String backupFileName(DateTime at) {
  final day = at.toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  return 'soretoday-backup-${day.year}-${two(day.month)}-${two(day.day)}.json';
}

/// Whether a decoded JSON document says it is a backup of this app.
bool isBackupDocument(Object? json) =>
    json is Map<String, Object?> && json['format'] == backupFormat;

/// The text of a backup file.
String encodeBackup(AppBackup backup) =>
    const JsonEncoder.withIndent(' ').convert(backupToJson(backup));

Map<String, Object?> backupToJson(AppBackup backup) => {
  'format': backupFormat,
  'version': backupVersion,
  'exportedAt': backup.exportedAt.toUtc().toIso8601String(),
  'settings': backup.settings,
  'exercises': [for (final exercise in backup.exercises) exercise.toJson()],
  'programs': [for (final program in backup.programs) program.toJson()],
  'routines': [for (final routine in backup.routines) routine.toJson()],
  'routineFolders': [
    for (final folder in backup.routineFolders) folder.toJson(),
  ],
  'workouts': [for (final workout in backup.workouts) workout.toJson()],
  'notes': [for (final note in backup.notes) note.toJson()],
  'progressResets': {
    for (final MapEntry(key: exerciseId, value: resetAt)
        in backup.progressResets.entries)
      exerciseId: resetAt.toUtc().toIso8601String(),
  },
  'gyms': [for (final gym in backup.gyms) gym.toJson()],
  'weekPlan': backup.weekPlan.toJson(),
  'dayMoves': [for (final move in backup.dayMoves) move.toJson()],
  'weighIns': [for (final weighIn in backup.weighIns) weighIn.toJson()],
  'plannedSessions': [
    for (final session in backup.plannedSessions) session.toJson(),
  ],
  'bodyMeasurements': [
    for (final measurement in backup.measurements) measurement.toJson(),
  ],
  if (backup.routes.isNotEmpty)
    'routes': [for (final route in backup.routes) route.toJson()],
  'wellnessDays': [
    for (final day in backup.wellnessDays)
      {'day': day.day.toIso(), ...day.toJson()},
  ],
  'wellnessCheckIns': [
    for (final checkIn in backup.wellnessCheckIns)
      {'day': checkIn.day.toIso(), ...checkIn.toJson()},
  ],
};

/// Reads the text of a backup file; throws a [BackupFormatException] when
/// it is not one this app can take in.
AppBackup decodeBackup(String text) {
  final Object? json;
  try {
    json = jsonDecode(text);
  } on FormatException {
    throw const BackupFormatException(BackupProblem.notABackup);
  }
  return backupFromJson(json);
}

AppBackup backupFromJson(Object? json) {
  if (json is! Map<String, Object?> || !isBackupDocument(json)) {
    throw const BackupFormatException(BackupProblem.notABackup);
  }
  final version = json['version'];
  if (version is! int || version < 1) {
    throw const BackupFormatException(BackupProblem.damaged);
  }
  if (version > backupVersion) {
    throw const BackupFormatException(BackupProblem.newerVersion);
  }
  try {
    return _read(json);
  } on TypeError {
    // A field of another kind than the format says, or a missing one.
    throw const BackupFormatException(BackupProblem.damaged);
  } on FormatException {
    throw const BackupFormatException(BackupProblem.damaged);
  }
}

AppBackup _read(Map<String, Object?> json) => AppBackup(
  exportedAt: DateTime.parse(json['exportedAt']! as String),
  settings: json['settings'] as Map<String, Object?>? ?? const {},
  exercises: _list(json['exercises'], Exercise.fromJson),
  programs: _list(json['programs'], ProgramBackup.fromJson),
  routines: _list(json['routines'], RoutineBackup.fromJson),
  // Backups written before folders existed have none.
  routineFolders: _list(json['routineFolders'], RoutineFolder.fromJson),
  workouts: _list(json['workouts'], Workout.fromJson),
  notes: _list(json['notes'], ExerciseNote.fromJson),
  progressResets: {
    for (final MapEntry(key: exerciseId, value: resetAt)
        in (json['progressResets'] as Map<String, Object?>? ?? const {})
            .entries)
      exerciseId: DateTime.parse(resetAt! as String),
  },
  // Backups written before gyms existed have none.
  gyms: _list(json['gyms'], Gym.fromJson),
  // Nor a week plan, moves or weigh-ins before those existed.
  weekPlan: WeekPlan.fromJson(
    json['weekPlan'] as Map<String, Object?>? ?? const {},
  ),
  dayMoves: _list(json['dayMoves'], DayMove.fromJson),
  weighIns: _list(json['weighIns'], WeighIn.fromJson),
  // Nor planned weeks before those existed.
  plannedSessions: _list(
    json['plannedSessions'],
    PlannedSessionBackup.fromJson,
  ),
  // Measurements of kinds this app does not know are left out.
  measurements: [
    for (final item in (json['bodyMeasurements'] as List<Object?>? ?? const []))
      ?Measurement.fromJson(item! as Map<String, Object?>),
  ],
  routes: _list(json['routes'], RouteBackup.fromJson),
  // Version 1 had no wellness days.
  wellnessDays: [
    for (final item in (json['wellnessDays'] as List<Object?>? ?? const []))
      ?_wellnessDay(item! as Map<String, Object?>),
  ],
  // Nor, before 3, check-ins.
  wellnessCheckIns: [
    for (final item in (json['wellnessCheckIns'] as List<Object?>? ?? const []))
      ?_checkIn(item! as Map<String, Object?>),
  ],
);

/// A check-in of `wellnessCheckIns`; `null` for one without a readable
/// date or without its three answers.
CheckIn? _checkIn(Map<String, Object?> json) {
  final day = CalendarDay.tryParse(json['day']! as String);
  return day == null ? null : CheckIn.fromJson(day, json);
}

/// A day of `wellnessDays`; `null` for one without a readable date.
WellnessDay? _wellnessDay(Map<String, Object?> json) {
  final day = CalendarDay.tryParse(json['day']! as String);
  return day == null ? null : WellnessDay.fromJson(day, json);
}

List<T> _list<T>(Object? value, T Function(Map<String, Object?>) fromJson) => [
  for (final item in (value as List<Object?>? ?? const []))
    fromJson(item! as Map<String, Object?>),
];
