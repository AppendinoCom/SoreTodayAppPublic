import 'dart:convert';

import '../library/exercise_library.dart';
import '../model/exercise.dart';
import '../model/program.dart';
import '../model/routine.dart';
import '../routine_folders/routine_shelf.dart';
import '../text/fold_text.dart';
import 'app_backup.dart';
import 'backup_codec.dart';

/// Marks a file as a plan shared from this app.
const planFormat = 'soretoday.plan';

/// Version of the plan file format; raise it when an older app could no
/// longer read what this one writes.
const planVersion = 1;

/// What a plan file carries.
enum PlanKind {
  /// One or several routines of the lifter's own.
  routines,

  /// One program with its days and weeks.
  program,
}

enum PlanProblem {
  /// Not a plan file of this app at all.
  notAPlan,

  /// A whole backup of this app, which is restored elsewhere.
  isBackup,

  /// Written by a newer app, in a format this one does not know.
  newerVersion,

  /// A plan file, but with something missing or of the wrong kind inside.
  damaged,
}

class PlanFormatException implements Exception {
  const PlanFormatException(this.problem);

  final PlanProblem problem;

  @override
  String toString() => 'PlanFormatException(${problem.name})';
}

/// Routines or a program to hand to someone, without anything the lifter
/// did: no workouts, no notes, no body data, no run of the program. The
/// routines and programs are in the shapes of a backup ([RoutineBackup],
/// [ProgramBackup]) so the file can be read wherever a backup can.
class PlanFile {
  const PlanFile({
    required this.kind,
    required this.exportedAt,
    this.name,
    this.exercises = const [],
    this.routines = const [],
    this.routineFolders = const [],
    this.programs = const [],
  });

  final PlanKind kind;
  final DateTime exportedAt;

  /// What the plan is called: the program's name or the one routine's.
  final String? name;

  /// The exercises the plan uses that are not in the bundled library,
  /// which every copy of the app has.
  final List<Exercise> exercises;
  final List<RoutineBackup> routines;

  /// The folders [routines] are filed in ([RoutineBackup.folderId]); an
  /// older app reads the routines without them.
  final List<RoutineFolder> routineFolders;

  /// Programs without their run and without the lifter's changes.
  final List<ProgramBackup> programs;
}

/// A file of [routines], in the order given, with the exercises they use
/// out of [catalogue].
PlanFile routinesPlan(
  List<RoutineBackup> routines,
  Map<String, Exercise> catalogue, {
  required DateTime at,
}) => PlanFile(
  kind: PlanKind.routines,
  exportedAt: at,
  name: routines.length == 1 ? routines.single.routine.name : null,
  exercises: _usedExercises([
    for (final entry in routines) ..._routineIds(entry.routine),
  ], catalogue),
  routines: routines,
);

/// A file of [program], with the exercises it uses out of [catalogue].
PlanFile programPlan(
  Program program,
  Map<String, Exercise> catalogue, {
  required DateTime at,
}) => PlanFile(
  kind: PlanKind.program,
  exportedAt: at,
  name: program.name,
  exercises: _usedExercises(_programIds(program), catalogue),
  programs: [ProgramBackup(program: program)],
);

Iterable<String> _routineIds(Routine routine) => [
  for (final slot in routine.slots) ...[
    slot.exerciseId,
    ...?slot.substitutionIds,
    ?slot.percentOf,
  ],
];

Iterable<String> _programIds(Program program) => [
  for (final day in program.days) ..._routineIds(day),
  for (final week in program.weeks)
    for (final patch in week.patches.values) ...[
      if (patch['exercise'] case final String id) id,
      if (patch['percentOf'] case final String id) id,
      if (patch['subs'] case final List<Object?> subs)
        ...subs.whereType<String>(),
    ],
];

/// The exercises of [ids] out of [catalogue] that are not the library's,
/// with the substitutes they name, each once.
List<Exercise> _usedExercises(
  Iterable<String> ids,
  Map<String, Exercise> catalogue,
) {
  final used = <String, Exercise>{};
  void add(String id, {required bool withSubstitutes}) {
    final exercise = catalogue[id];
    if (exercise == null || used.containsKey(id)) return;
    if (exercise.source == ExerciseSource.library) return;
    used[id] = exercise;
    if (!withSubstitutes) return;
    for (final sub in exercise.substitutionIds) {
      add(sub, withSubstitutes: false);
    }
  }

  for (final id in ids) {
    add(id, withSubstitutes: true);
  }
  return used.values.toList();
}

/// `plan-push-day-2026-12-05.json`, by the plan's name and the local day
/// of [PlanFile.exportedAt].
String planFileName(PlanFile plan) {
  final day = plan.exportedAt.toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  final slug = foldText(plan.name ?? plan.kind.name)
      .replaceAll(RegExp('[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-|-$'), '');
  final stem = slug.isEmpty ? plan.kind.name : slug;
  return 'plan-$stem-${day.year}-${two(day.month)}-${two(day.day)}.json';
}

/// The text of a plan file.
String encodePlanFile(PlanFile plan) =>
    const JsonEncoder.withIndent(' ').convert(planFileToJson(plan));

Map<String, Object?> planFileToJson(PlanFile plan) => {
  'format': planFormat,
  'kind': plan.kind.name,
  'version': planVersion,
  'exportedAt': plan.exportedAt.toUtc().toIso8601String(),
  'name': ?plan.name,
  'exercises': [for (final exercise in plan.exercises) exercise.toJson()],
  if (plan.routines.isNotEmpty)
    'routines': [for (final routine in plan.routines) routine.toJson()],
  if (plan.routineFolders.isNotEmpty)
    'routineFolders': [
      for (final folder in plan.routineFolders) folder.toJson(),
    ],
  if (plan.programs.isNotEmpty)
    'programs': [for (final program in plan.programs) program.toJson()],
};

/// Reads the text of a plan file; throws a [PlanFormatException] when it
/// is not one this app can take in.
PlanFile decodePlanFile(String text) {
  final Object? json;
  try {
    json = jsonDecode(text);
  } on FormatException {
    throw const PlanFormatException(PlanProblem.notAPlan);
  }
  if (isBackupDocument(json)) {
    throw const PlanFormatException(PlanProblem.isBackup);
  }
  if (json is! Map<String, Object?> || json['format'] != planFormat) {
    throw const PlanFormatException(PlanProblem.notAPlan);
  }
  final version = json['version'];
  if (version is! int || version < 1) {
    throw const PlanFormatException(PlanProblem.damaged);
  }
  if (version > planVersion) {
    throw const PlanFormatException(PlanProblem.newerVersion);
  }
  try {
    return _read(json);
  } on TypeError {
    throw const PlanFormatException(PlanProblem.damaged);
  } on FormatException {
    throw const PlanFormatException(PlanProblem.damaged);
  } on ArgumentError {
    // An unknown kind of plan.
    throw const PlanFormatException(PlanProblem.damaged);
  }
}

PlanFile _read(Map<String, Object?> json) => PlanFile(
  kind: PlanKind.values.byName(json['kind']! as String),
  exportedAt: DateTime.parse(json['exportedAt']! as String),
  name: json['name'] as String?,
  exercises: [
    for (final exercise in _maps(json['exercises']))
      // A plan never brings the library: every copy of the app has it.
      if (!(exercise['id']! as String).startsWith(libraryIdPrefix))
        Exercise.fromJson(exercise),
  ],
  routines: [
    for (final routine in _maps(json['routines']))
      RoutineBackup.fromJson(routine),
  ],
  routineFolders: [
    for (final folder in _maps(json['routineFolders']))
      RoutineFolder.fromJson(folder),
  ],
  programs: [
    for (final program in _maps(json['programs']))
      // Only the plan comes in, whatever else a file may carry.
      ProgramBackup(program: ProgramBackup.fromJson(program).program),
  ],
);

Iterable<Map<String, Object?>> _maps(Object? value) =>
    (value as List<Object?>? ?? const []).cast<Map<String, Object?>>();
