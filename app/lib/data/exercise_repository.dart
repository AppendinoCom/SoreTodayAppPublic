import 'package:drift/drift.dart';

import '../domain/model/exercise.dart';
import '../domain/model/workout.dart';
import 'db/app_database.dart';

/// Exercises and what the lifter keeps about them.
class ExerciseRepository {
  ExerciseRepository(this._db);

  final AppDatabase _db;

  /// Saves exercises a program brings. One that is already known keeps
  /// what only the lifter decides (whether it is their own, whether they
  /// deleted it) and where it comes from.
  Future<void> saveAll(Iterable<Exercise> exercises) => _db.batch(
    (batch) => batch.insertAllOnConflictUpdate(_db.exercises, [
      for (final exercise in exercises) _row(exercise),
    ]),
  );

  /// Saves exercises exactly as given, with where they come from, the
  /// lifter's own and deleted ones included: what a backup holds, or what
  /// the library brings.
  Future<void> restoreAll(Iterable<Exercise> exercises) => _db.batch(
    (batch) => batch.insertAllOnConflictUpdate(_db.exercises, [
      for (final exercise in exercises) _fullRow(exercise),
    ]),
  );

  /// Saves one of the lifter's own exercises, new or edited.
  Future<void> saveCustom(Exercise exercise) => _db
      .into(_db.exercises)
      .insertOnConflictUpdate(
        _fullRow(exercise).copyWith(
          source: const Value(ExerciseSource.own),
          isCustom: const Value(true),
        ),
      );

  /// Sets or, with `null`, removes the video link of any exercise.
  Future<void> setVideoUrl(String id, String? videoUrl) =>
      (_db.update(_db.exercises)..where((row) => row.id.equals(id))).write(
        ExercisesCompanion(videoUrl: Value(videoUrl)),
      );

  ExercisesCompanion _fullRow(Exercise exercise) => _row(exercise).copyWith(
    inputMode: Value(exercise.inputMode),
    isCustom: Value(exercise.isCustom),
    isArchived: Value(exercise.isArchived),
    source: Value(exercise.source),
    libraryId: Value(exercise.libraryId),
    instructions: Value(exercise.instructions),
  );

  /// Deletes one of the lifter's own exercises. One that was trained is
  /// only archived, so the workouts it is in still know its name.
  Future<void> deleteCustom(String id) => _db.transaction(() async {
    final used =
        await (_db.select(_db.workoutExercises)
              ..where((e) => e.exerciseId.equals(id))
              ..limit(1))
            .getSingleOrNull();
    final mine = _db.exercises.id.equals(id) & _db.exercises.isCustom;
    if (used != null) {
      await (_db.update(_db.exercises)..where((_) => mine)).write(
        const ExercisesCompanion(isArchived: Value(true)),
      );
      return;
    }
    final deleted = await (_db.delete(_db.exercises)..where((_) => mine)).go();
    if (deleted > 0) {
      await (_db.delete(
        _db.exerciseNotes,
      )..where((note) => note.exerciseId.equals(id))).go();
    }
  });

  /// Every exercise by its id, archived ones included.
  Future<Map<String, Exercise>> all() async {
    final rows = await _db.select(_db.exercises).get();
    return {for (final row in rows) row.id: _exercise(row)};
  }

  /// The exercises programs brought.
  Future<List<Exercise>> broughtByPrograms() async {
    final rows = _db.select(_db.exercises)
      ..where(
        (row) =>
            row.source.equalsValue(ExerciseSource.program) & row.isCustom.not(),
      );
    return [for (final row in await rows.get()) _exercise(row)];
  }

  /// Whether the bundled library has been brought in.
  Future<bool> hasLibrary() async {
    final rows = _db.select(_db.exercises)
      ..where((row) => row.source.equalsValue(ExerciseSource.library))
      ..limit(1);
    return await rows.getSingleOrNull() != null;
  }

  /// Saves notes; a note is known by its exercise and the moment it was
  /// written, so saving one again updates it.
  Future<void> saveNotes(Iterable<ExerciseNote> notes) => _db.batch(
    (batch) => batch.insertAllOnConflictUpdate(_db.exerciseNotes, [
      for (final note in notes)
        ExerciseNotesCompanion.insert(
          id: _noteId(note),
          exerciseId: note.exerciseId,
          body: note.text,
          createdAt: note.createdAt.toUtc(),
          editedAt: Value(note.editedAt?.toUtc()),
          programId: Value(note.position?.programId),
          cycle: Value(note.position?.cycle),
          weekNumber: Value(note.position?.weekNumber),
          dayId: Value(note.position?.dayId),
          sortOrder: Value(note.sortOrder),
        ),
    ]),
  );

  /// Puts saved notes at their [ExerciseNote.sortOrder], nothing else
  /// changed. A note is found by its exercise and when it was written, as
  /// a row synced or imported may carry another id.
  Future<void> placeNotes(Iterable<ExerciseNote> notes) =>
      _db.transaction(() async {
        for (final note in notes) {
          await (_db.update(_db.exerciseNotes)..where(
                (row) =>
                    row.exerciseId.equals(note.exerciseId) &
                    row.createdAt.equals(note.createdAt.toUtc()),
              ))
              .write(ExerciseNotesCompanion(sortOrder: Value(note.sortOrder)));
        }
      });

  /// Saves the new [note] first among the exercise's notes, [placed] (the
  /// others, moved down one place, `addNoteFirst`) with it.
  Future<void> addNote(ExerciseNote note, Iterable<ExerciseNote> placed) =>
      _db.transaction(() async {
        await placeNotes(placed);
        await saveNotes([note]);
      });

  Future<void> deleteNote(ExerciseNote note) => (_db.delete(
    _db.exerciseNotes,
  )..where((row) => row.id.equals(_noteId(note)))).go();

  /// The most recent note of each of [exerciseIds] that has one.
  Future<Map<String, ExerciseNote>> latestNotes(Set<String> exerciseIds) async {
    final query = _db.select(_db.exerciseNotes)
      ..where((note) => note.exerciseId.isIn(exerciseIds))
      ..orderBy([(note) => OrderingTerm.asc(note.createdAt)]);
    return {for (final row in await query.get()) row.exerciseId: _note(row)};
  }

  /// Every note on [exerciseIds], newest first.
  Future<List<ExerciseNote>> notesOf(Set<String> exerciseIds) async {
    final query = _db.select(_db.exerciseNotes)
      ..where((note) => note.exerciseId.isIn(exerciseIds))
      ..orderBy([(note) => OrderingTerm.desc(note.createdAt)]);
    return [for (final row in await query.get()) _note(row)];
  }

  Future<void> saveProgressResets(Map<String, DateTime> resets) => _db.batch(
    (batch) => batch.insertAllOnConflictUpdate(_db.progressResets, [
      for (final MapEntry(key: exerciseId, value: resetAt) in resets.entries)
        ProgressResetsCompanion.insert(
          exerciseId: exerciseId,
          resetAt: resetAt.toUtc(),
        ),
    ]),
  );

  ExercisesCompanion _row(Exercise exercise) => ExercisesCompanion.insert(
    id: exercise.id,
    name: exercise.storedName,
    primaryMuscles: exercise.primaryMuscles,
    secondaryMuscles: exercise.secondaryMuscles,
    equipment: exercise.equipment,
    videoUrl: Value(exercise.videoUrl),
    note: Value(exercise.note),
    substitutionIds: exercise.substitutionIds,
    libraryId: Value.absentIfNull(exercise.libraryId),
    instructions: exercise.instructions.isEmpty
        ? const Value.absent()
        : Value(exercise.instructions),
  );
}

Exercise _exercise(ExerciseRow row) => Exercise(
  id: row.id,
  name: row.name,
  primaryMuscles: row.primaryMuscles,
  secondaryMuscles: row.secondaryMuscles,
  equipment: row.equipment,
  videoUrl: row.videoUrl,
  note: row.note,
  substitutionIds: row.substitutionIds,
  inputMode: row.inputMode,
  source: row.isCustom ? ExerciseSource.own : row.source,
  libraryId: row.libraryId,
  instructions: row.instructions,
  isArchived: row.isArchived,
);

String _noteId(ExerciseNote note) =>
    exerciseNoteId(note.exerciseId, note.createdAt);

/// The id of the note on [exerciseId] written at [createdAt].
String exerciseNoteId(String exerciseId, DateTime createdAt) =>
    '$exerciseId@${createdAt.toUtc().toIso8601String()}';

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
