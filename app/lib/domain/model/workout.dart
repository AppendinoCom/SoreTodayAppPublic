import '../cardio/cardio_metrics.dart';
import '../wellness/workout_readiness.dart';
import 'planned_set.dart';
import 'routine.dart';

/// Where in a program run a workout or note belongs.
class ProgramPosition {
  const ProgramPosition({
    required this.programId,
    required this.cycle,
    required this.weekNumber,
    required this.dayId,
  });

  factory ProgramPosition.fromJson(Map<String, Object?> json) =>
      ProgramPosition(
        programId: json['program']! as String,
        cycle: json['cycle']! as int,
        weekNumber: json['week']! as int,
        dayId: json['day']! as String,
      );

  final String programId;

  /// How many times the program has been started, counting from 1.
  final int cycle;
  final int weekNumber;
  final String dayId;

  Map<String, Object?> toJson() => {
    'program': programId,
    'cycle': cycle,
    'week': weekNumber,
    'day': dayId,
  };
}

/// One set as it was actually done.
class LoggedSet {
  const LoggedSet({
    required this.type,
    required this.index,
    required this.loggedAt,
    this.weight,
    this.weightText,
    this.reps,
    this.seconds,
    this.meters,
    this.rir,
    this.restSecondsActual,
    this.modifiedAt,
    this.cardio,
  });

  factory LoggedSet.fromJson(Map<String, Object?> json) => LoggedSet(
    type: SetType.fromJson(json['type'] as String?),
    index: json['index']! as int,
    loggedAt: DateTime.parse(json['at']! as String),
    weight: json['weight'] as num?,
    weightText: json['weightText'] as String?,
    reps: json['reps'] as int?,
    seconds: json['seconds'] as int?,
    meters: json['meters'] as num?,
    rir: json['rir'] as num?,
    restSecondsActual: json['rest'] as int?,
    modifiedAt: _date(json['modifiedAt']),
    cardio: CardioMetrics.fromJson(json['cardio']),
  );

  final SetType type;

  /// Position among the sets of the same [type] of its exercise, from 0.
  final int index;
  final DateTime loggedAt;
  final num? weight;

  /// What was used instead of a weight, e.g. a band colour.
  final String? weightText;
  final int? reps;

  /// How long a static hold was kept, when the set is one; for an
  /// exercise logged by distance, how long the set took.
  final int? seconds;

  /// The distance covered, in metres, for an exercise logged by distance.
  final num? meters;
  final num? rir;

  /// Rest actually taken after the set.
  final int? restSecondsActual;
  final DateTime? modifiedAt;

  /// Incline, level, heart rate and the like of a cardio set.
  final CardioMetrics? cardio;

  Map<String, Object?> toJson() => {
    if (type != SetType.working) 'type': type.name,
    'index': index,
    'weight': ?weight,
    'weightText': ?weightText,
    'reps': ?reps,
    'seconds': ?seconds,
    'meters': ?meters,
    'rir': ?rir,
    'rest': ?restSecondsActual,
    'at': loggedAt.toIso8601String(),
    'modifiedAt': ?modifiedAt?.toIso8601String(),
    'cardio': ?cardio?.toJson(),
  };
}

/// The sets done of one exercise in a workout.
class WorkoutExercise {
  const WorkoutExercise({
    required this.exerciseId,
    this.slotId,
    this.sets = const [],
    this.isSkipped = false,
    this.extraSets = const {},
    this.removedSets = const {},
    this.completedAt,
  });

  factory WorkoutExercise.fromJson(
    Map<String, Object?> json,
  ) => WorkoutExercise(
    exerciseId: json['exercise']! as String,
    slotId: json['slot'] as String?,
    sets: [
      for (final set in (json['sets'] as List<Object?>? ?? const []))
        LoggedSet.fromJson(set! as Map<String, Object?>),
    ],
    isSkipped: json['skipped'] as bool? ?? false,
    extraSets: {
      for (final MapEntry(:key, :value)
          in (json['extraSets'] as Map<String, Object?>? ?? const {}).entries)
        SetType.values.byName(key): value! as int,
    },
    removedSets: removedSetsFromJson(json['removedSets']),
    completedAt: _date(json['completedAt']),
  );

  /// The exercise actually done, which may be a substitute.
  final String exerciseId;

  /// The routine slot it was done for; `null` for an exercise added freely.
  final String? slotId;
  final List<LoggedSet> sets;

  /// The lifter passed on the exercise in this workout.
  final bool isSkipped;

  /// Sets the lifter added on top of the plan, per kind of set; they stay
  /// on the sheet whether or not they are logged yet.
  final Map<SetType, int> extraSets;

  /// Sets the lifter took out of this workout, per kind of set: their
  /// indexes among the sets of that kind, planned or added. The plan keeps
  /// them; in this workout they are neither shown nor asked for, and a
  /// progression reads them as not done, like the open sets of an
  /// exercise completed early.
  final Map<SetType, List<int>> removedSets;

  /// When the lifter called the exercise done with planned sets still
  /// open (Complete exercise). The sets not logged by then were not done:
  /// they are neither performed nor failed. `null` while every planned
  /// set is still to be done, and for an exercise finished set by set.
  final DateTime? completedAt;

  Map<String, Object?> toJson() => {
    'exercise': exerciseId,
    'slot': ?slotId,
    'sets': [for (final set in sets) set.toJson()],
    if (isSkipped) 'skipped': true,
    if (extraSets.isNotEmpty)
      'extraSets': {
        for (final MapEntry(:key, :value) in extraSets.entries) key.name: value,
      },
    if (removedSets.isNotEmpty) 'removedSets': removedSetsToJson(removedSets),
    'completedAt': ?completedAt?.toIso8601String(),
  };
}

/// [Workout.importedFrom] of a workout another app recorded in Apple
/// Health.
const importedFromAppleHealth = 'apple_health';

/// [Workout.importedFrom] of a workout another app recorded in Health
/// Connect.
const importedFromHealthConnect = 'health_connect';

/// A training session. With a [position] it is a day of a program run;
/// without one it is a free workout, which carries its own [plan].
class Workout {
  const Workout({
    required this.id,
    required this.startedAt,
    this.completedAt,
    this.position,
    this.plan,
    this.routineId,
    this.name,
    this.exerciseOrder,
    this.slotPatches = const {},
    this.importedFrom,
    this.readiness,
    this.note,
    this.pausedSeconds = 0,
    this.pausedAt,
    this.exercises = const [],
  });

  factory Workout.fromJson(Map<String, Object?> json) => Workout(
    id: json['id']! as String,
    startedAt: DateTime.parse(json['startedAt']! as String),
    completedAt: _date(json['completedAt']),
    position: json['position'] == null
        ? null
        : ProgramPosition.fromJson(json['position']! as Map<String, Object?>),
    plan: json['plan'] == null
        ? null
        : Routine.fromJson(json['plan']! as Map<String, Object?>),
    routineId: json['routine'] as String?,
    name: json['name'] as String?,
    exerciseOrder: (json['order'] as List<Object?>?)?.cast<String>(),
    slotPatches: {
      for (final MapEntry(:key, :value)
          in (json['slotPatches'] as Map<String, Object?>? ?? const {}).entries)
        key: value! as Map<String, Object?>,
    },
    importedFrom: json['importedFrom'] as String?,
    readiness: WorkoutReadiness.fromJson(json['readiness']),
    note: json['note'] as String?,
    pausedSeconds: (json['pausedSeconds'] as num?)?.toInt() ?? 0,
    pausedAt: _date(json['pausedAt']),
    exercises: [
      for (final e in (json['exercises'] as List<Object?>? ?? const []))
        WorkoutExercise.fromJson(e! as Map<String, Object?>),
    ],
  );

  final String id;
  final DateTime startedAt;
  final DateTime? completedAt;
  final ProgramPosition? position;

  /// The plan of a free workout: a snapshot of the routine it started
  /// from, changed as the lifter adds and removes exercises and sets.
  /// `null` for a day of a program run, whose plan is the program's.
  final Routine? plan;

  /// The stored routine a free workout started from, if any.
  final String? routineId;

  /// What a free workout is called, mostly the name of its routine.
  final String? name;

  /// The order the lifter put the exercises of a program day in for this
  /// workout only: plan slot ids, and `/exerciseId` for an exercise added
  /// outside the plan. `null` keeps the plan's order. A free workout
  /// orders its own [plan] instead.
  final List<String>? exerciseOrder;

  /// What the lifter changed about a program day's exercises for this
  /// workout only: a JSON merge patch of slot fields per slot id (see
  /// `applySlotPatch`), laid over the program's plan of the day. Empty for
  /// none. A free workout changes its own [plan] instead.
  final Map<String, Map<String, Object?>> slotPatches;

  /// The health store another app recorded this workout in, when it was
  /// imported from there ([importedFromAppleHealth],
  /// [importedFromHealthConnect]); `null` for one logged in this app. It
  /// syncs with the workout, so every device and the API know it.
  final String? importedFrom;

  /// The workout's Readiness mark (docs/wellness/READINESS_PLAN.md §11.8):
  /// started kept at last time's weights or made lighter for the day's
  /// Readiness. `null` for an ordinary workout. It syncs with the workout.
  final WorkoutReadiness? readiness;

  /// The lifter's note on the whole workout: how it went, what to change
  /// next time. `null` for none. It syncs with the workout.
  final String? note;

  /// Seconds spent in pauses already ended; the workout's time leaves them
  /// out.
  final int pausedSeconds;

  /// When the pause going on now began; `null` while the workout runs.
  final DateTime? pausedAt;
  final List<WorkoutExercise> exercises;

  bool get isFree => position == null;

  bool get isPaused => pausedAt != null;

  /// It came in from a health store rather than being logged here.
  bool get isImported => importedFrom != null;

  Map<String, Object?> toJson() => {
    'id': id,
    'startedAt': startedAt.toIso8601String(),
    'completedAt': ?completedAt?.toIso8601String(),
    'position': ?position?.toJson(),
    'plan': ?plan?.toJson(),
    'routine': ?routineId,
    'name': ?name,
    'order': ?exerciseOrder,
    if (slotPatches.isNotEmpty) 'slotPatches': slotPatches,
    'importedFrom': ?importedFrom,
    'readiness': ?readiness?.toJson(),
    'note': ?note,
    if (pausedSeconds > 0) 'pausedSeconds': pausedSeconds,
    'pausedAt': ?pausedAt?.toIso8601String(),
    'exercises': [for (final exercise in exercises) exercise.toJson()],
  };
}

/// A lifter's own note on an exercise, kept with its date.
class ExerciseNote {
  const ExerciseNote({
    required this.exerciseId,
    required this.text,
    required this.createdAt,
    this.editedAt,
    this.position,
    this.sortOrder,
  });

  factory ExerciseNote.fromJson(Map<String, Object?> json) => ExerciseNote(
    exerciseId: json['exercise']! as String,
    text: json['text']! as String,
    createdAt: DateTime.parse(json['createdAt']! as String),
    editedAt: _date(json['editedAt']),
    position: json['position'] == null
        ? null
        : ProgramPosition.fromJson(json['position']! as Map<String, Object?>),
    sortOrder: (json['order'] as num?)?.toInt(),
  );

  final String exerciseId;
  final String text;
  final DateTime createdAt;
  final DateTime? editedAt;

  /// Where in the program the note was written, if it was.
  final ProgramPosition? position;

  /// Where the lifter put the note among the exercise's notes, `0` first;
  /// `null` for a note never placed (written before notes had an order, or
  /// by an older app), which follows the placed ones, newest first. The
  /// first note is the one a workout shows on the exercise.
  final int? sortOrder;

  /// The same note at [order] among the exercise's notes.
  ExerciseNote placedAt(int order) => ExerciseNote(
    exerciseId: exerciseId,
    text: text,
    createdAt: createdAt,
    editedAt: editedAt,
    position: position,
    sortOrder: order,
  );

  Map<String, Object?> toJson() => {
    'exercise': exerciseId,
    'text': text,
    'createdAt': createdAt.toIso8601String(),
    'editedAt': ?editedAt?.toIso8601String(),
    'position': ?position?.toJson(),
    'order': ?sortOrder,
  };
}

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

/// [WorkoutExercise.removedSets] as JSON: set type to its sorted indexes,
/// kinds without any left out.
Map<String, Object?> removedSetsToJson(Map<SetType, List<int>> removed) => {
  for (final MapEntry(:key, :value) in removed.entries)
    if (value.isNotEmpty) key.name: ([...value]..sort()),
};

Map<SetType, List<int>> removedSetsFromJson(Object? json) => {
  for (final MapEntry(:key, :value)
      in (json as Map<String, Object?>? ?? const {}).entries)
    SetType.values.byName(key): [
      for (final index in value! as List<Object?>) index! as int,
    ],
};
