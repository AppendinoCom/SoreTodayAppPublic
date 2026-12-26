import '../model/workout.dart';

/// The notes of one exercise in the lifter's order: the placed ones by
/// their place, then the never-placed ones newest first (the order notes
/// had before the lifter could move them). The first is the one a workout
/// shows on the exercise.
List<ExerciseNote> orderedNotes(Iterable<ExerciseNote> notes) =>
    [...notes]..sort(_compare);

int _compare(ExerciseNote a, ExerciseNote b) {
  final (left, right) = (a.sortOrder, b.sortOrder);
  if (left != null && right != null && left != right) {
    return left.compareTo(right);
  }
  if (left != null && right == null) return -1;
  if (left == null && right != null) return 1;
  return b.createdAt.compareTo(a.createdAt);
}

/// [notes] with the note at [from] moved to [to] (its index once moved).
List<ExerciseNote> movedNote(List<ExerciseNote> notes, int from, int to) {
  if (from < 0 || from >= notes.length) return notes;
  final moved = [...notes];
  final note = moved.removeAt(from);
  moved.insert(to.clamp(0, moved.length), note);
  return moved;
}

/// What to save so one exercise's notes stand as in [ordered]: each note
/// placed at its index there, only those whose place in [stored] (the
/// notes as saved) is not that already.
List<ExerciseNote> notesToPlace(
  List<ExerciseNote> ordered,
  Iterable<ExerciseNote> stored,
) {
  final places = {for (final note in stored) _key(note): note.sortOrder};
  return [
    for (final (index, note) in ordered.indexed)
      if (!places.containsKey(_key(note)) || places[_key(note)] != index)
        note.placedAt(index),
  ];
}

/// What to save to add [note] to an exercise whose notes are [stored]:
/// the new note goes first, so it is the one a workout shows, and the
/// others move down one place in their order (notes never placed are
/// placed where they stand). Moving another note to the top changes that.
({ExerciseNote note, List<ExerciseNote> placed}) addNoteFirst(
  Iterable<ExerciseNote> stored,
  ExerciseNote note,
) {
  final others = orderedNotes(stored);
  final placed = notesToPlace([note, ...others], stored);
  return (note: placed.first, placed: placed.skip(1).toList());
}

/// A note is known by its exercise and the moment it was written.
(String, DateTime) _key(ExerciseNote note) =>
    (note.exerciseId, note.createdAt.toUtc());
