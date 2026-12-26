import 'package:collection/collection.dart';

import '../model/exercise.dart';
import 'exercise_library.dart';

/// What `Exercise.libraryId` holds once the lifter said an exercise is not
/// the library exercise it was paired with: the name matching at start
/// leaves it unpaired from then on. No library id looks like it.
const unlinkedLibraryId = '-';

/// Whether [exercise] is paired with an exercise of the library.
bool isLinkedToLibrary(Exercise exercise) {
  final id = exercise.libraryId;
  return id != null && id != unlinkedLibraryId;
}

/// Whether the lifter may pair [exercise] with a library exercise by hand:
/// one a program brought or they made, not yet paired, not deleted.
bool canLinkToLibrary(Exercise exercise) =>
    exercise.source != ExerciseSource.library &&
    !exercise.isArchived &&
    !isLinkedToLibrary(exercise);

/// Whether the lifter may take the pairing of [exercise] back.
bool canUnlinkFromLibrary(Exercise exercise) =>
    exercise.source != ExerciseSource.library &&
    !exercise.isArchived &&
    isLinkedToLibrary(exercise);

/// The library exercise [chosen] stands for: itself when it is one of the
/// library, its twin when it is paired with one; `null` otherwise.
/// [catalogue] is every exercise of the app by its id.
Exercise? libraryTwinOf(Exercise chosen, Map<String, Exercise> catalogue) {
  if (chosen.source == ExerciseSource.library) return chosen;
  if (!isLinkedToLibrary(chosen)) return null;
  final twin = catalogue['$libraryIdPrefix${chosen.libraryId}'];
  return twin?.source == ExerciseSource.library ? twin : null;
}

/// [exercise] paired with the library exercise [twin]: it takes the
/// muscles, equipment and steps it lacks from there and keeps its own id,
/// name, video, note and all it already had.
Exercise linkToLibrary(Exercise exercise, Exercise twin) {
  final primary = exercise.primaryMuscles.isEmpty
      ? twin.primaryMuscles
      : exercise.primaryMuscles;
  return exercise.copyWith(
    libraryId: () => twin.libraryId,
    primaryMuscles: primary,
    secondaryMuscles: exercise.secondaryMuscles.isEmpty
        ? [
            for (final muscle in twin.secondaryMuscles)
              if (!primary.contains(muscle)) muscle,
          ]
        : exercise.secondaryMuscles,
    equipment: exercise.equipment.isEmpty ? twin.equipment : exercise.equipment,
    instructions: exercise.instructions.isEmpty
        ? twin.instructions
        : exercise.instructions,
  );
}

/// [exercise] no longer paired with the library: the steps it had from
/// its [twin] go, and it is not paired again by its name. The muscles and
/// equipment stay; they may be the lifter's or the program's own, and the
/// lifter's own exercise can be edited.
Exercise unlinkFromLibrary(Exercise exercise, {Exercise? twin}) {
  final steps = twin?.instructions ?? const <String>[];
  final fromTwin =
      steps.isNotEmpty &&
      const ListEquality<String>().equals(steps, exercise.instructions);
  return exercise.copyWith(
    libraryId: () => unlinkedLibraryId,
    instructions: fromTwin ? const [] : exercise.instructions,
  );
}
