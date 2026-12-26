import '../model/workout.dart';
import 'periods.dart';

/// The notes of [notes] that belong to [workout]: written on one of its
/// exercises, either at the same place in the program or, where a note or
/// the workout has no such place, on the same day.
List<ExerciseNote> notesOfWorkout(
  Workout workout,
  Iterable<ExerciseNote> notes,
) {
  final exerciseIds = {for (final e in workout.exercises) e.exerciseId};
  final place = workout.position;
  final day = dayOf(workout.startedAt);
  return [
    for (final note in notes)
      if (exerciseIds.contains(note.exerciseId))
        if (place != null && note.position != null
            ? _isSamePlace(place, note.position!)
            : dayOf(note.createdAt) == day)
          note,
  ];
}

bool _isSamePlace(ProgramPosition a, ProgramPosition b) =>
    a.programId == b.programId &&
    a.cycle == b.cycle &&
    a.weekNumber == b.weekNumber &&
    a.dayId == b.dayId;
