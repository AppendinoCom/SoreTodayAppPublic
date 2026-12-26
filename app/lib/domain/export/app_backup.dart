export 'planned_backup.dart';

import '../body/measurement.dart';

import 'dart:convert';

import '../body_weight/body_weight.dart';
import 'planned_backup.dart';
import '../routine_folders/routine_shelf.dart';
import '../gym/gym.dart';
import '../model/exercise.dart';
import '../model/program.dart';
import '../model/routine.dart';
import '../model/slot_change.dart';
import '../model/workout.dart';
import '../run/program_run.dart';
import '../run/skipped_day.dart';
import '../week_plan/week_plan.dart';
import '../wellness/check_in.dart';
import '../wellness/wellness_day.dart';
import 'route_backup.dart';

/// Where the lifter stands in a program they have started.
class RunState {
  const RunState({
    required this.cycle,
    required this.isActive,
    required this.startedAt,
    this.pausedAt,
    this.pointer,
    this.skipped = const [],
  });

  factory RunState.fromJson(Map<String, Object?> json) => RunState(
    cycle: json['cycle']! as int,
    isActive: json['active'] as bool? ?? false,
    startedAt: DateTime.parse(json['startedAt']! as String),
    pausedAt: json['pausedAt'] == null
        ? null
        : DateTime.parse(json['pausedAt']! as String),
    pointer: switch (json['next']) {
      {
        'week': final int week,
        'day': final String dayId,
        'setAt': final String setAt,
      } =>
        RunPointer(
          weekNumber: week,
          dayId: dayId,
          setAt: DateTime.parse(setAt),
        ),
      _ => null,
    },
    skipped: [
      if (json['skipped'] case final List<Object?> entries)
        for (final entry in entries)
          if (entry case {
            'cycle': final int cycle,
            'week': final int week,
            'day': final String dayId,
            'at': final String at,
          })
            SkippedDay(
              cycle: cycle,
              weekNumber: week,
              dayId: dayId,
              skippedAt: DateTime.parse(at),
            ),
    ],
  );

  final int cycle;

  /// The program the lifter follows now; at most one run is.
  final bool isActive;
  final DateTime startedAt;
  final DateTime? pausedAt;

  /// The day the lifter moved "up next" to; `null` follows the log.
  final RunPointer? pointer;

  /// Days the lifter skipped, of every cycle.
  final List<SkippedDay> skipped;

  Map<String, Object?> toJson() => {
    'cycle': cycle,
    'active': isActive,
    'startedAt': startedAt.toUtc().toIso8601String(),
    'pausedAt': ?pausedAt?.toUtc().toIso8601String(),
    if (pointer case final pointer?)
      'next': {
        'week': pointer.weekNumber,
        'day': pointer.dayId,
        'setAt': pointer.setAt.toUtc().toIso8601String(),
      },
    if (skipped.isNotEmpty)
      'skipped': [
        for (final day in skipped)
          {
            'cycle': day.cycle,
            'week': day.weekNumber,
            'day': day.dayId,
            'at': day.skippedAt.toUtc().toIso8601String(),
          },
      ],
  };
}

/// A program with what the lifter has made of it.
class ProgramBackup {
  const ProgramBackup({
    required this.program,
    this.run,
    this.changes = const [],
    this._original,
    this.hasOriginal = true,
  });

  /// A backup leaves `original` out when it is the program itself (and
  /// backups from before it left it out always), and writes `null` for a
  /// program the lifter made.
  factory ProgramBackup.fromJson(Map<String, Object?> json) => ProgramBackup(
    program: Program.fromJson(json['program']! as Map<String, Object?>),
    original: json['original'] == null
        ? null
        : Program.fromJson(json['original']! as Map<String, Object?>),
    hasOriginal: !json.containsKey('original') || json['original'] != null,
    run: json['run'] == null
        ? null
        : RunState.fromJson(json['run']! as Map<String, Object?>),
    changes: [
      for (final change in (json['changes'] as List<Object?>? ?? const []))
        SlotChange.fromJson(change! as Map<String, Object?>),
    ],
  );

  /// The plan without its exercises; those are in [AppBackup.exercises].
  final Program program;

  /// `null` for a program that was never started.
  final RunState? run;

  /// The lifter's own changes to the plan, in the order they were made.
  final List<SlotChange> changes;

  final Program? _original;

  /// `false` for a program the lifter made, which has no version to go
  /// back to.
  final bool hasOriginal;

  /// The program as it was brought in, before the lifter edited it: what
  /// "reset to original" goes back to. Left out, it is [program] itself.
  /// `null` when [hasOriginal] is `false`.
  Program? get original => hasOriginal ? _original ?? program : null;

  Map<String, Object?> toJson() => {
    'program': program.toJson(),
    if (!hasOriginal)
      'original': null
    else if (_original case final original?
        when jsonEncode(original.toJson()) != jsonEncode(program.toJson()))
      'original': original.toJson(),
    'run': ?run?.toJson(),
    if (changes.isNotEmpty)
      'changes': [for (final change in changes) change.toJson()],
  };
}

/// A routine of the lifter's own with when it was made and last changed.
/// Routines stand in a backup in the lifter's order.
class RoutineBackup {
  const RoutineBackup({
    required this.routine,
    required this.createdAt,
    required this.updatedAt,
    this.folderId,
  });

  factory RoutineBackup.fromJson(Map<String, Object?> json) => RoutineBackup(
    routine: Routine.fromJson(json['routine']! as Map<String, Object?>),
    createdAt: DateTime.parse(json['createdAt']! as String),
    updatedAt: DateTime.parse(json['updatedAt']! as String),
    folderId: json['folderId'] as String?,
  );

  final Routine routine;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// The folder of [AppBackup.routineFolders] it is filed in.
  final String? folderId;

  Map<String, Object?> toJson() => {
    'routine': routine.toJson(),
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'folderId': ?folderId,
  };
}

/// How much a backup holds, to tell the lifter what came in or went out.
class BackupSummary {
  const BackupSummary({
    required this.programCount,
    required this.routineCount,
    required this.exerciseCount,
    required this.workoutCount,
    required this.setCount,
    required this.noteCount,
    required this.settingCount,
    this.gymCount = 0,
  });

  final int programCount;
  final int routineCount;
  final int gymCount;
  final int exerciseCount;
  final int workoutCount;
  final int setCount;
  final int noteCount;
  final int settingCount;
}

/// Everything the app keeps for a lifter, as one document.
class AppBackup {
  const AppBackup({
    required this.exportedAt,
    this.settings = const {},
    this.exercises = const [],
    this.programs = const [],
    this.routines = const [],
    this.routineFolders = const [],
    this.workouts = const [],
    this.notes = const [],
    this.progressResets = const {},
    this.gyms = const [],
    this.weekPlan = const WeekPlan(),
    this.dayMoves = const [],
    this.weighIns = const [],
    this.plannedSessions = const [],
    this.measurements = const [],
    this.routes = const [],
    this.wellnessDays = const [],
    this.wellnessCheckIns = const [],
  });

  final DateTime exportedAt;

  /// Settings by their storage key, as stored.
  final Map<String, Object?> settings;
  final List<Exercise> exercises;
  final List<ProgramBackup> programs;

  /// The lifter's routines outside any program, in their order.
  final List<RoutineBackup> routines;

  /// The folders the routines are filed in, in the lifter's order.
  final List<RoutineFolder> routineFolders;
  final List<Workout> workouts;
  final List<ExerciseNote> notes;

  /// Exercise id to the moment its progress baseline was restarted.
  final Map<String, DateTime> progressResets;

  /// The lifter's gyms in their order. Which one is active is a setting.
  final List<Gym> gyms;

  /// The lifter's standing week.
  final WeekPlan weekPlan;

  /// The workouts moved in the week the backup was made; older moves are
  /// over and not kept.
  final List<DayMove> dayMoves;

  /// Every weigh-in, oldest first.
  final List<WeighIn> weighIns;

  /// The items of the planned weeks.
  final List<PlannedSessionBackup> plannedSessions;

  /// Every body measurement, oldest first. Progress photos are never in a
  /// backup: they stay on the phone.
  final List<Measurement> measurements;

  /// GPS routes, only when the lifter put them in backups (Settings); the
  /// sets carry their distance, time, climb and splits either way.
  final List<RouteBackup> routes;

  /// Every stored wellness day, oldest first: sleep and heart data
  /// (docs/WELLNESS.md §1.7). The scores are not kept; they are worked out
  /// again from the days.
  final List<WellnessDay> wellnessDays;

  /// Every morning check-in, oldest first (docs/WELLNESS.md §6.3).
  final List<CheckIn> wellnessCheckIns;

  BackupSummary get summary => BackupSummary(
    programCount: programs.length,
    routineCount: routines.length,
    gymCount: gyms.length,
    exerciseCount: exercises.length,
    workoutCount: workouts.length,
    setCount: workouts
        .expand((workout) => workout.exercises)
        .fold(0, (count, exercise) => count + exercise.sets.length),
    noteCount: notes.length,
    settingCount: settings.length,
  );
}
