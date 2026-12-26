import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';

import '../domain/builtin/former_exercises.dart';
import '../domain/model/exercise.dart';
import '../domain/model/program.dart';
import '../domain/model/routine.dart';
import '../domain/model/slot_change.dart';
import '../domain/plan/update/exercise_refresh.dart';
import '../domain/plan/update/former_ids.dart';
import '../domain/plan/update/pinned_defaults.dart';
import 'db/app_database.dart';
import 'exercise_repository.dart';

/// Moves what the lifter logged, wrote and planned under a former id of an
/// exercise to the id it has today, so its history is one again. Call it
/// in the transaction that brings the exercise of today in. Only rows that
/// name a former id are written, so each is a change of its own to sync,
/// and a second move has nothing to do.
class FormerIdMove {
  const FormerIdMove(this._db);

  final AppDatabase _db;

  /// Everything the lifter has under a former id of [latest], the exercises
  /// a program or a routine just brought. [known] are those the app had
  /// before that, [former] what earlier versions said. An exercise of the
  /// lifter's own that goes by such an id is another one and stays.
  Future<void> into(
    Iterable<Exercise> latest, {
    required Map<String, Exercise> known,
    required FormerExercises former,
  }) async {
    final ids = {
      for (final MapEntry(:key, :value) in former.idsBefore(latest).entries)
        if (known[key]?.source == ExerciseSource.program) key: value,
    };
    final videos = videosSetBefore(
      ids,
      latest: latest,
      known: known,
      former: former,
    );
    for (final MapEntry(key: id, value: video) in videos.entries) {
      await ExerciseRepository(_db).setVideoUrl(id, video);
    }
    await ofExercises(ids);
  }

  /// Everything about [exercises], wherever it is. The former exercise is
  /// archived, not deleted: a file from another device may still name it.
  Future<void> ofExercises(FormerIds exercises) async {
    if (exercises.isEmpty) return;
    await _keepWords(exercises);
    for (final MapEntry(key: former, value: now) in exercises.entries) {
      await _db.customUpdate(
        'UPDATE workout_exercises SET exercise_id = ? WHERE exercise_id = ?',
        variables: [Variable(now), Variable(former)],
        updates: {_db.workoutExercises},
      );
      await _moveNotes(former, now);
      await _moveReset(former, now);
    }
    for (final (table, column) in <(TableInfo<Table, Object?>, String)>[
      (_db.programs, 'document'),
      (_db.programs, 'original'),
      (_db.routines, 'document'),
      (_db.slotChanges, 'patch'),
      (_db.workouts, 'plan'),
      (_db.workouts, 'slot_patches'),
      (_db.workouts, 'exercise_order'),
    ]) {
      await _renameInJson(table, column, exercises);
    }
    await _renameInSubstitutions(exercises);
    for (final former in exercises.keys) {
      await _archive(former);
    }
  }

  /// The places of [slots] in the workouts of the program [programId].
  Future<void> ofSlots(FormerIds slots, {required String programId}) async {
    for (final MapEntry(key: former, value: now) in slots.entries) {
      await _db.customUpdate(
        'UPDATE workout_exercises SET slot_id = ? WHERE slot_id = ? '
        'AND workout_id IN (SELECT id FROM workouts WHERE program_id = ?)',
        variables: [
          for (final id in [now, former, programId]) Variable(id),
        ],
        updates: {_db.workoutExercises},
      );
    }
    for (final column in ['slot_patches', 'exercise_order']) {
      await _renameInJson(_db.workouts, column, slots, programId: programId);
    }
  }

  /// Lets every plan that relies on what a former exercise says say it
  /// itself: the exercise of today may say something else.
  Future<void> _keepWords(FormerIds exercises) async {
    final known = await ExerciseRepository(_db).all();
    Program kept(Program program) =>
        withFormerDefaults(program, exercises, known: known);
    Program read(String document) =>
        Program.fromJson(jsonDecode(document) as Map<String, Object?>);
    for (final (id, text) in await _naming(
      _db.programs,
      'document',
      exercises,
    )) {
      final before = read(text), after = kept(before);
      await _write(_db.programs, 'document', id, jsonEncode(after.toJson()));
      await _keepSwaps(before, after);
    }
    for (final (id, text) in await _naming(
      _db.programs,
      'original',
      exercises,
    )) {
      final after = kept(read(text));
      await _write(_db.programs, 'original', id, jsonEncode(after.toJson()));
    }
    for (final (id, text) in await _naming(
      _db.routines,
      'document',
      exercises,
    )) {
      final routine = Routine.fromJson(
        jsonDecode(text) as Map<String, Object?>,
      );
      final after = kept(
        Program(id: routine.id, name: routine.name, days: [routine]),
      ).days.single;
      await _write(_db.routines, 'document', id, jsonEncode(after.toJson()));
    }
  }

  /// A swap on a slot that says more itself now does not take that over.
  Future<void> _keepSwaps(Program before, Program after) async {
    final rows = await (_db.select(
      _db.slotChanges,
    )..where((row) => row.programId.equals(before.id))).get();
    for (final row in rows) {
      final patch = row.patch;
      if (patch == null) continue;
      final change = SlotChange(
        slotId: row.slotId,
        cycle: row.cycle,
        weekNumber: row.weekNumber,
        dayId: row.dayId,
        patch: jsonDecode(patch) as Map<String, Object?>,
      );
      final kept = withoutPinsOfSwapped(
        [change],
        before: before,
        after: after,
      ).single;
      if (const DeepCollectionEquality().equals(kept.patch, change.patch)) {
        continue;
      }
      await (_db.update(_db.slotChanges)
            ..where((each) => each.id.equals(row.id)))
          .write(SlotChangesCompanion(patch: Value(jsonEncode(kept.patch))));
    }
  }

  Future<void> _archive(String former) =>
      (_db.update(_db.exercises)..where(
            (row) => row.id.equals(former) & row.isArchived.equals(false),
          ))
          .write(const ExercisesCompanion(isArchived: Value(true)));

  /// Writes the ids of today into every document of [column] that names a
  /// former one.
  Future<void> _renameInJson(
    TableInfo<Table, Object?> table,
    String column,
    FormerIds ids, {
    String? programId,
  }) async {
    for (final (id, text) in await _naming(
      table,
      column,
      ids,
      programId: programId,
    )) {
      final today = documentOfToday(jsonDecode(text), ids);
      await _write(table, column, id, jsonEncode(today));
    }
  }

  /// What stands in for an exercise is offered under its id of today.
  Future<void> _renameInSubstitutions(FormerIds ids) async {
    for (final (id, text) in await _naming(
      _db.exercises,
      'substitution_ids',
      ids,
    )) {
      final today = substitutionsOfToday(
        jsonDecode(text) as List<Object?>,
        ids,
        of: id,
      );
      await _write(_db.exercises, 'substitution_ids', id, jsonEncode(today));
    }
  }

  /// The rows of [table] whose [column] names one of [ids], each with its
  /// id and the document. An id in a document is a whole JSON string, as a
  /// value or as a key.
  Future<List<(String, String)>> _naming(
    TableInfo<Table, Object?> table,
    String column,
    FormerIds ids, {
    String? programId,
  }) async {
    if (ids.isEmpty) return const [];
    final names = List.filled(ids.length, 'instr($column, ?) > 0').join(' OR ');
    final rows = await _db
        .customSelect(
          'SELECT id, $column AS document FROM ${table.actualTableName} '
          'WHERE ($names)${programId == null ? '' : ' AND program_id = ?'}',
          variables: [
            for (final former in ids.keys) Variable('"$former"'),
            if (programId != null) Variable(programId),
          ],
        )
        .get();
    return [
      for (final row in rows)
        (row.read<String>('id'), row.read<String>('document')),
    ];
  }

  Future<void> _write(
    TableInfo<Table, Object?> table,
    String column,
    String id,
    String document,
  ) => _db.customUpdate(
    'UPDATE ${table.actualTableName} SET $column = ?1 '
    'WHERE id = ?2 AND $column <> ?1',
    variables: [Variable(document), Variable(id)],
    updates: {table},
  );

  /// A note is found again by an id made of its exercise and the moment it
  /// was written, so the id moves with it. Two of the same moment are told
  /// apart by a millisecond.
  Future<void> _moveNotes(String former, String now) async {
    final notes = await (_db.select(
      _db.exerciseNotes,
    )..where((row) => row.exerciseId.isIn([former, now]))).get();
    final taken = {for (final note in notes) note.id};
    for (final note in notes) {
      if (note.exerciseId != former) continue;
      var writtenAt = note.createdAt;
      while (!taken.add(exerciseNoteId(now, writtenAt))) {
        writtenAt = writtenAt.add(const Duration(milliseconds: 1));
      }
      await (_db.update(
        _db.exerciseNotes,
      )..where((row) => row.id.equals(note.id))).write(
        ExerciseNotesCompanion(
          id: Value(exerciseNoteId(now, writtenAt)),
          exerciseId: Value(now),
          createdAt: Value(writtenAt),
        ),
      );
    }
  }

  /// Progress counts from the later of the two moments.
  Future<void> _moveReset(String former, String now) async {
    final resets = {
      for (final row in await (_db.select(
        _db.progressResets,
      )..where((row) => row.exerciseId.isIn([former, now]))).get())
        row.exerciseId: row.resetAt,
    };
    final moved = resets[former];
    if (moved == null) return;
    await (_db.delete(
      _db.progressResets,
    )..where((row) => row.exerciseId.equals(former))).go();
    if (resets[now]?.isAfter(moved) ?? false) return;
    await _db
        .into(_db.progressResets)
        .insertOnConflictUpdate(
          ProgressResetsCompanion.insert(exerciseId: now, resetAt: moved),
        );
  }
}
