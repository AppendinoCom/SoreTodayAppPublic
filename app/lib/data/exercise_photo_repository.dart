import 'dart:io';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'db/app_database.dart';
import 'photo_folder.dart';

/// The lifter's photos of their own exercises, at most one each. The
/// records are in the database, the files in a folder of the app; neither
/// leaves the phone.
class ExercisePhotoRepository {
  ExercisePhotoRepository(this._db, Future<Directory> Function() folder)
    : _files = PhotoFolder(folder);

  final AppDatabase _db;
  final PhotoFolder _files;

  /// The photo's file of every exercise that has one, by exercise id.
  Future<Map<String, File>> all() async => {
    for (final row in await _db.select(_db.exercisePhotos).get())
      row.exerciseId: await _files.fileOf(row.fileName),
  };

  /// Keeps a copy of [source] as the photo of the exercise, in place of
  /// the one it had.
  Future<void> save(
    String exerciseId,
    File source, {
    required DateTime addedAt,
  }) async {
    final old = await _rowOf(exerciseId);
    // A name of its own, so a picture still held in memory is never shown
    // for the new one.
    final fileName = await _files.keep(source, name: const Uuid().v7());
    await _db
        .into(_db.exercisePhotos)
        .insertOnConflictUpdate(
          ExercisePhotosCompanion.insert(
            exerciseId: exerciseId,
            fileName: fileName,
            addedAt: addedAt.toUtc(),
          ),
        );
    if (old != null) await _files.delete(old.fileName);
  }

  /// Deletes the photo of the exercise, if it has one.
  Future<void> delete(String exerciseId) async {
    final row = await _rowOf(exerciseId);
    if (row != null) await _delete(row);
  }

  /// Deletes the photos of exercises that are gone: deleted here, on
  /// another device, or with an account's data. An exercise that was only
  /// archived is still there and keeps its photo.
  Future<void> deleteOrphans() async {
    final exercises = _db.selectOnly(_db.exercises)
      ..addColumns([_db.exercises.id]);
    final orphans = _db.select(_db.exercisePhotos)
      ..where((row) => row.exerciseId.isNotInQuery(exercises));
    for (final row in await orphans.get()) {
      await _delete(row);
    }
  }

  /// Deletes every photo's file; the records go elsewhere.
  Future<void> deleteAllFiles() => _files.deleteAll();

  Stream<void> changes() =>
      _db.tableUpdates(TableUpdateQuery.onTable(_db.exercisePhotos));

  Future<ExercisePhotoRow?> _rowOf(String exerciseId) => (_db.select(
    _db.exercisePhotos,
  )..where((row) => row.exerciseId.equals(exerciseId))).getSingleOrNull();

  Future<void> _delete(ExercisePhotoRow row) async {
    await (_db.delete(
      _db.exercisePhotos,
    )..where((other) => other.exerciseId.equals(row.exerciseId))).go();
    await _files.delete(row.fileName);
  }
}
