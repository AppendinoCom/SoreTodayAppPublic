import '../model/exercise.dart';
import '../model/planned_set.dart';
import '../model/routine.dart';
import '../model/slot.dart';
import '../model/workout.dart';
import 'foreign_exercises.dart';
import 'foreign_history.dart';
import 'foreign_names.dart';
import 'stable_id.dart';

/// A file of another app as it will be taken in: the workouts, the
/// exercises to make and the notes, with what the lifter sees before
/// anything is written.
class ForeignImport {
  const ForeignImport({
    required this.history,
    required this.names,
    required this.workouts,
    required this.notes,
  });

  final ForeignHistory history;
  final ResolvedNames names;

  /// Workouts outside any program, oldest first.
  final List<Workout> workouts;
  final List<ExerciseNote> notes;

  ForeignFormat get format => history.format;

  int get setCount => workouts.fold(
    0,
    (count, workout) =>
        workout.exercises.fold(count, (sum, e) => sum + e.sets.length),
  );

  DateTime? get firstDay => workouts.isEmpty ? null : workouts.first.startedAt;
  DateTime? get lastDay => workouts.isEmpty ? null : workouts.last.startedAt;

  /// The file's names, A to Z.
  List<ResolvedName> get resolved =>
      names.byName.values.toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  /// How many exercises of this app the matched and picked names are.
  int get matchedCount => {
    for (final name in names.byName.values)
      if (name.origin != NameOrigin.created) name.exerciseId,
  }.length;

  /// How many exercises of the lifter's own the import makes.
  int get createdCount => names.newExercises.length;

  /// Names nothing was found for, A to Z.
  List<ResolvedName> get unmatched => [
    for (final name in resolved)
      if (name.origin == NameOrigin.created) name,
  ];
}

/// Turns [history] into what this app keeps, with the exercise of each
/// name decided by [resolveNames]. Every id comes from the file's content,
/// so taking the same file in again replaces what it brought the first
/// time and adds nothing.
ForeignImport convertForeignHistory(
  ForeignHistory history, {
  required ForeignNameMatcher matcher,
  required Map<String, Exercise> existing,
  Map<String, String> picked = const {},
}) {
  final names = resolveNames(
    history,
    matcher: matcher,
    existing: existing,
    picked: picked,
  );
  final workouts = <Workout>[];
  final notes = <ExerciseNote>[];
  for (final foreign in history.workouts) {
    final converted = _convert(foreign, (name) => names.byName[name]!);
    workouts.add(converted.workout);
    notes.addAll(converted.notes);
  }
  return ForeignImport(
    history: history,
    names: names,
    workouts: workouts,
    notes: notes,
  );
}

/// The id of the workout an import makes of [workout].
String importedWorkoutId(ForeignWorkout workout) =>
    'import.${stableIdOf(workout.key)}';

/// The exercises of a workout merged by the exercise they are taken in
/// as: two names the lifter mapped to one exercise become one entry.
class _Entry {
  _Entry(this.exerciseId);

  final String exerciseId;
  final List<ForeignSet> sets = [];
  final List<String> notes = [];
}

({Workout workout, List<ExerciseNote> notes}) _convert(
  ForeignWorkout foreign,
  ResolvedName Function(String name) resolve,
) {
  final id = importedWorkoutId(foreign);
  final entries = <String, _Entry>{};
  for (final exercise in foreign.exercises) {
    final exerciseId = resolve(exercise.name).exerciseId;
    final entry = entries.putIfAbsent(exerciseId, () => _Entry(exerciseId));
    entry.sets.addAll(exercise.sets);
    for (final note in [
      exercise.note,
      for (final set in exercise.sets) set.note,
    ]) {
      if (note != null && !entry.notes.contains(note)) entry.notes.add(note);
    }
  }
  final slots = <Slot>[];
  final exercises = <WorkoutExercise>[];
  for (final (position, entry) in entries.values.indexed) {
    final slot = _slot('$id.$position', entry);
    slots.add(slot);
    exercises.add(
      WorkoutExercise(
        exerciseId: entry.exerciseId,
        slotId: slot.id,
        sets: _loggedSets(entry.sets, foreign.startedAt),
      ),
    );
  }
  final workout = Workout(
    id: id,
    startedAt: foreign.startedAt,
    // A workout without a finish would count as still under way.
    completedAt: foreign.endedAt ?? foreign.startedAt,
    plan: Routine(id: id, name: foreign.title ?? '', slots: slots),
    name: foreign.title,
    exercises: exercises,
  );
  return (workout: workout, notes: _notes(foreign, entries.values.toList()));
}

/// The plan of an imported workout: what was done, as plain sets. An
/// exercise with a distance on any set is logged by time and distance.
Slot _slot(String id, _Entry entry) {
  final timed = entry.sets.every(
    (set) => (set.seconds ?? 0) > 0 && (set.reps ?? 0) == 0,
  );
  final hasDistance = entry.sets.any((set) => set.meters != null);
  return Slot(
    id: id,
    exerciseId: entry.exerciseId,
    inputMode: hasDistance
        ? SetInputMode.distance
        : timed
        ? SetInputMode.time
        : SetInputMode.numeric,
    sets: [
      for (final type in SetType.values)
        for (final set in entry.sets)
          if (_typeOf(set) == type) PlannedSet(type: type),
    ],
  );
}

SetType _typeOf(ForeignSet set) => switch (set.kind) {
  ForeignSetKind.warmup => SetType.warmup,
  ForeignSetKind.working => SetType.working,
  ForeignSetKind.drop => SetType.drop,
  ForeignSetKind.partial => SetType.partial,
  ForeignSetKind.hold => SetType.hold,
  ForeignSetKind.myoRep => SetType.myoRep,
  ForeignSetKind.extension => SetType.extension,
};

/// The sets as logged, each counted among the sets of its kind. Effort is
/// kept only where the file rates it: reps in reserve are taken as they
/// are, an RPE becomes `10 − RPE` reps in reserve, a set marked as taken
/// to failure without a rating is RIR 0, and a warm-up rated only by RPE
/// never has one.
List<LoggedSet> _loggedSets(List<ForeignSet> sets, DateTime at) {
  final counts = <SetType, int>{};
  return [
    for (final set in sets)
      LoggedSet(
        type: _typeOf(set),
        index: counts.update(_typeOf(set), (n) => n + 1, ifAbsent: () => 0),
        loggedAt: at,
        weight: set.weightKg,
        weightText: set.weightText,
        reps: set.reps,
        seconds: set.seconds,
        meters: set.meters,
        rir: _rirOf(set),
        restSecondsActual: set.restSeconds,
        cardio: set.cardio,
      ),
  ];
}

num? _rirOf(ForeignSet set) {
  if (set.rir case final rir?) return rir;
  if (set.kind == ForeignSetKind.warmup) return null;
  final rpe = set.rpe;
  if (rpe != null) return 10 - rpe;
  return set.toFailure ? 0 : null;
}

/// One note per exercise of the workout, written when it started. The
/// workout's own note goes with its first exercise, as this app keeps
/// notes on exercises only.
List<ExerciseNote> _notes(ForeignWorkout foreign, List<_Entry> entries) => [
  for (final (index, entry) in entries.indexed)
    if ([if (index == 0) ?foreign.note, ...entry.notes].join('\n')
        case final text when text.isNotEmpty)
      ExerciseNote(
        exerciseId: entry.exerciseId,
        text: text,
        createdAt: foreign.startedAt,
      ),
];
