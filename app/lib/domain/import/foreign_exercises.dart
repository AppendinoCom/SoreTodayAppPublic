import '../library/exercise_matching.dart';
import '../model/exercise.dart';
import '../model/slot.dart';
import 'foreign_history.dart';
import 'foreign_names.dart';
import 'stable_id.dart';

/// How a name of the file became an exercise of this app.
enum NameOrigin {
  /// Found in the library or among the lifter's exercises.
  matched,

  /// The lifter chose the exercise in the preview.
  picked,

  /// Nothing fits; a new exercise of the lifter's own is made.
  created,
}

/// One name of the file and the exercise it is taken in as.
class ResolvedName {
  const ResolvedName({
    required this.name,
    required this.exerciseId,
    required this.origin,
    required this.setCount,
  });

  /// As the file writes it.
  final String name;
  final String exerciseId;
  final NameOrigin origin;

  /// How many sets of the file are of it.
  final int setCount;
}

/// What the names of a file come to.
class ResolvedNames {
  const ResolvedNames({
    required this.byName,
    required this.newExercises,
    required this.libraryExercises,
  });

  /// Every name of the file, by the name.
  final Map<String, ResolvedName> byName;

  /// Exercises of the lifter's own that the import makes.
  final List<Exercise> newExercises;

  /// Library exercises the import uses, to be put in where missing.
  final List<Exercise> libraryExercises;
}

/// The id of the exercise an import makes for [name]: the same for every
/// spelling of the name and in every import.
String importedExerciseId(String name) {
  final key = matchKey(name);
  return 'own.import.${stableIdOf(key.isEmpty ? name : key)}';
}

/// Decides which exercise each name of [history] is. A name the lifter
/// [picked] an exercise for is that one; otherwise one of the lifter's
/// [existing] exercises of the same name, then the library, and when
/// nothing fits a new exercise of their own with what the file says.
ResolvedNames resolveNames(
  ForeignHistory history, {
  required ForeignNameMatcher matcher,
  required Map<String, Exercise> existing,
  Map<String, String> picked = const {},
}) {
  final byKey = _byNameKey(existing.values);
  final uses = _uses(history);
  final byName = <String, ResolvedName>{};
  final created = <String, Exercise>{};
  final library = <String, Exercise>{};
  for (final MapEntry(key: name, value: use) in uses.entries) {
    ResolvedName resolved(String id, NameOrigin origin) => ResolvedName(
      name: name,
      exerciseId: id,
      origin: origin,
      setCount: use.sets.length,
    );
    final choice = picked[name];
    final known = byKey[matchKey(name)];
    final entry = choice == null && known == null
        ? matcher.match(name, history.format)
        : null;
    final newId = importedExerciseId(name);
    if (choice != null) {
      byName[name] = resolved(choice, NameOrigin.picked);
    } else if (known != null) {
      byName[name] = resolved(known.id, NameOrigin.matched);
    } else if (entry != null) {
      byName[name] = resolved(entry.exerciseId, NameOrigin.matched);
      library[entry.exerciseId] = entry.toExercise();
    } else if (existing.containsKey(newId)) {
      byName[name] = resolved(newId, NameOrigin.matched);
    } else {
      byName[name] = resolved(newId, NameOrigin.created);
      created.putIfAbsent(newId, () => _newExercise(newId, name, use));
    }
  }
  return ResolvedNames(
    byName: byName,
    newExercises: created.values.toList(),
    libraryExercises: [
      for (final exercise in library.values)
        if (!existing.containsKey(exercise.id)) exercise,
    ],
  );
}

/// The lifter's exercises by what their names have in common; of two with
/// the same name their own wins over a program's, a program's over the
/// library's. Deleted ones do not count.
Map<String, Exercise> _byNameKey(Iterable<Exercise> exercises) {
  int rank(Exercise exercise) => switch (exercise.source) {
    ExerciseSource.own => 0,
    ExerciseSource.program => 1,
    ExerciseSource.library => 2,
  };
  final byKey = <String, Exercise>{};
  for (final exercise in exercises) {
    if (exercise.isArchived) continue;
    final key = matchKey(exercise.storedName);
    final known = byKey[key];
    if (key.isNotEmpty && (known == null || rank(exercise) < rank(known))) {
      byKey[key] = exercise;
    }
  }
  return byKey;
}

/// Everything the file has of each name, in the order the names come.
class _Use {
  String? category;
  final List<ForeignSet> sets = [];
}

Map<String, _Use> _uses(ForeignHistory history) {
  final uses = <String, _Use>{};
  for (final workout in history.workouts) {
    for (final exercise in workout.exercises) {
      final use = uses.putIfAbsent(exercise.name, _Use.new);
      use.category ??= exercise.category;
      use.sets.addAll(exercise.sets);
    }
  }
  return uses;
}

Exercise _newExercise(String id, String name, _Use use) {
  final muscle = muscleOfCategory(use.category);
  final timed = use.sets.every(
    (set) => (set.seconds ?? 0) > 0 && (set.reps ?? 0) == 0,
  );
  final hasDistance = use.sets.any((set) => set.meters != null);
  return Exercise(
    id: id,
    name: name,
    primaryMuscles: [?muscle],
    equipment: equipmentOfName(name),
    inputMode: hasDistance
        ? SetInputMode.distance
        : timed
        ? SetInputMode.time
        : null,
    source: ExerciseSource.own,
  );
}
