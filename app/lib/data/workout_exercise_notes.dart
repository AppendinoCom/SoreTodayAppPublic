import 'package:drift/drift.dart';

import '../domain/model/workout.dart';
import '../domain/notes/note_order.dart';
import 'db/app_database.dart';

/// The lifter's notes on exercises, as a workout reads and removes them.
/// (Writing one is the exercise repository's `saveNotes`.)
class WorkoutExerciseNotes {
  WorkoutExerciseNotes(this._db);

  final AppDatabase _db;

  /// Every note of each of [exerciseIds] that has any, in the lifter's
  /// order (`orderedNotes`): the first is the one the workout shows.
  Future<Map<String, List<ExerciseNote>>> of(Set<String> exerciseIds) async {
    final query = _db.select(_db.exerciseNotes)
      ..where((note) => note.exerciseId.isIn(exerciseIds));
    final notes = <String, List<ExerciseNote>>{};
    for (final row in await query.get()) {
      notes.putIfAbsent(row.exerciseId, () => []).add(_note(row));
    }
    return {
      for (final MapEntry(:key, :value) in notes.entries)
        key: orderedNotes(value),
    };
  }

  /// Removes a note; it is known by its exercise and when it was written.
  Future<void> delete(ExerciseNote note) =>
      (_db.delete(_db.exerciseNotes)..where(
            (row) =>
                row.exerciseId.equals(note.exerciseId) &
                row.createdAt.equals(note.createdAt.toUtc()),
          ))
          .go();
}

ExerciseNote _note(ExerciseNoteRow row) => ExerciseNote(
  exerciseId: row.exerciseId,
  text: row.body,
  createdAt: row.createdAt,
  editedAt: row.editedAt,
  position: row.programId == null
      ? null
      : ProgramPosition(
          programId: row.programId!,
          cycle: row.cycle!,
          weekNumber: row.weekNumber!,
          dayId: row.dayId!,
        ),
  sortOrder: row.sortOrder,
);
