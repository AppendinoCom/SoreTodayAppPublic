import 'package:collection/collection.dart';

import '../model/exercise.dart';
import 'exercise_library.dart';
import 'exercise_matching.dart';
import 'library_link.dart';

/// The exercises to write so that [known], everything the app has, holds
/// the library of [matcher] and knows which of its own exercises the
/// library also has. Writing them and asking again gives nothing.
///
/// With [refresh], for a library version the app has not seen: every
/// library exercise is added or brought up to date. What the lifter set
/// on one stays: its video link, its note, that they hid it.
///
/// Always: an exercise a program brought is matched to the library by its
/// name ([matchName], by default [LibraryMatcher.match]) and takes from
/// there what it lacks; one an earlier version paired wrongly
/// ([isMispaired]) is matched anew. It keeps its id, so the lifter's
/// history stays with it. The lifter's own exercises are never
/// touched, nor one the lifter unpaired (`unlinkFromLibrary`).
List<Exercise> librarySeed(
  Iterable<Exercise> known,
  LibraryMatcher matcher, {
  required bool refresh,
  LibraryEntry? Function(String name)? matchName,
  bool Function(Exercise exercise)? isMispaired,
}) {
  final match = matchName ?? matcher.match;
  final byId = {for (final exercise in known) exercise.id: exercise};
  final changed = <Exercise>[];
  if (refresh) {
    for (final entry in matcher.library.entries) {
      final old = byId[entry.exerciseId];
      if (old == null) {
        changed.add(entry.toExercise());
      } else if (!old.isCustom) {
        final fresh = _refreshed(old, entry);
        if (!sameExercise(old, fresh)) changed.add(fresh);
      }
    }
  }
  for (final exercise in known) {
    if (exercise.source != ExerciseSource.program) continue;
    // The lifter said it is not the library exercise its name matches.
    if (exercise.libraryId == unlinkedLibraryId) continue;
    final wrong = isMispaired?.call(exercise) ?? false;
    final paired = wrong ? null : matcher.library.byId[exercise.libraryId];
    final entry = paired ?? match(exercise.name);
    if (entry == null) {
      if (wrong) changed.add(_unpaired(exercise));
      continue;
    }
    final enriched = enrichFromLibrary(exercise, entry);
    if (!sameExercise(exercise, enriched)) changed.add(enriched);
  }
  return changed;
}

/// [exercise] with what it lacks taken from the library's [entry]:
/// muscles and equipment where it has none, and the entry's steps. Its
/// id, name, video and notes are its own.
Exercise enrichFromLibrary(Exercise exercise, LibraryEntry entry) {
  final primary = exercise.primaryMuscles.isEmpty
      ? entry.primaryMuscles
      : exercise.primaryMuscles;
  return exercise.copyWith(
    libraryId: () => entry.id,
    primaryMuscles: primary,
    secondaryMuscles: exercise.secondaryMuscles.isEmpty
        ? [
            for (final muscle in entry.secondaryMuscles)
              if (!primary.contains(muscle)) muscle,
          ]
        : exercise.secondaryMuscles,
    equipment: exercise.equipment.isEmpty
        ? entry.equipment
        : exercise.equipment,
    instructions: entry.steps,
  );
}

/// [exercise] without the library exercise it is not, and without the
/// steps it had from there. The muscles and equipment stay: a program names
/// them as well.
Exercise _unpaired(Exercise exercise) =>
    exercise.copyWith(libraryId: () => null, instructions: const []);

/// A library exercise the app already has, as the library now has it.
Exercise _refreshed(Exercise old, LibraryEntry entry) => Exercise(
  id: old.id,
  name: entry.name,
  primaryMuscles: entry.primaryMuscles,
  secondaryMuscles: entry.secondaryMuscles,
  equipment: entry.equipment,
  videoUrl: old.videoUrl,
  note: old.note,
  substitutionIds: old.substitutionIds,
  inputMode: entry.inputMode,
  source: ExerciseSource.library,
  libraryId: entry.id,
  instructions: entry.steps,
  isArchived: old.isArchived,
);

/// Whether [a] and [b] are the same in every field.
bool sameExercise(Exercise a, Exercise b) =>
    const DeepCollectionEquality().equals(a.toJson(), b.toJson());

/// The library exercises a backup has to carry: those the lifter changed
/// (a video link, a note, hidden). The rest comes with the app.
bool isChangedLibraryExercise(Exercise exercise) =>
    exercise.source == ExerciseSource.library &&
    (exercise.videoUrl != null || exercise.note != null || exercise.isArchived);

/// The exercises a lifter browses and picks from: none they deleted, and
/// no library exercise that one of their program's exercises already is.
/// A library exercise in [used] stays, whatever else there is: the lifter
/// trained it under that name.
List<Exercise> browsableExercises(
  Iterable<Exercise> exercises, {
  Set<String> used = const {},
}) {
  final taken = {
    for (final exercise in exercises)
      if (exercise.source != ExerciseSource.library && !exercise.isArchived)
        ?exercise.libraryId,
  };
  return [
    for (final exercise in exercises)
      if (!exercise.isArchived &&
          (exercise.source != ExerciseSource.library ||
              !taken.contains(exercise.libraryId) ||
              used.contains(exercise.id)))
        exercise,
  ];
}
