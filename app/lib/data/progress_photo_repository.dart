import 'dart:io';

import 'package:drift/drift.dart';

import '../domain/body/progress_photo.dart';
import '../domain/week_plan/calendar_day.dart';
import 'db/app_database.dart';
import 'photo_folder.dart';

/// Progress photos on this device. The records are in the database, the
/// files in a folder of the app; neither leaves the phone.
class ProgressPhotoRepository {
  ProgressPhotoRepository(this._db, Future<Directory> Function() folder)
    : _files = PhotoFolder(folder);

  final AppDatabase _db;
  final PhotoFolder _files;

  /// Every photo, oldest first.
  Future<List<ProgressPhoto>> all() async {
    final rows = _db.select(_db.progressPhotos)
      ..orderBy([(row) => OrderingTerm.asc(row.addedAt)]);
    return [for (final row in await rows.get()) _photo(row)];
  }

  /// The file of [photo].
  Future<File> fileOf(ProgressPhoto photo) => _files.fileOf(photo.fileName);

  /// Copies [source] into the photo folder and records it.
  Future<ProgressPhoto> add({
    required String id,
    required File source,
    required CalendarDay day,
    required DateTime addedAt,
    PhotoPose? pose,
  }) async {
    final fileName = await _files.keep(source, name: id);
    final photo = ProgressPhoto(
      id: id,
      day: day,
      fileName: fileName,
      pose: pose,
      addedAt: addedAt,
    );
    await _db
        .into(_db.progressPhotos)
        .insert(
          ProgressPhotosCompanion.insert(
            id: id,
            day: day.toIso(),
            fileName: fileName,
            pose: Value(pose?.wire),
            addedAt: addedAt.toUtc(),
          ),
        );
    return photo;
  }

  /// Changes the day or pose of a photo.
  Future<void> update(String id, {required CalendarDay day, PhotoPose? pose}) =>
      (_db.update(_db.progressPhotos)..where((row) => row.id.equals(id))).write(
        ProgressPhotosCompanion(
          day: Value(day.toIso()),
          pose: Value(pose?.wire),
        ),
      );

  /// Deletes the record and the file.
  Future<void> delete(ProgressPhoto photo) async {
    await (_db.delete(
      _db.progressPhotos,
    )..where((row) => row.id.equals(photo.id))).go();
    await _files.delete(photo.fileName);
  }

  /// Deletes every file in the photo folder; the records go elsewhere.
  Future<void> deleteAllFiles() => _files.deleteAll();

  Stream<void> changes() =>
      _db.tableUpdates(TableUpdateQuery.onAllTables([_db.progressPhotos]));
}

ProgressPhoto _photo(ProgressPhotoRow row) => ProgressPhoto(
  id: row.id,
  day: CalendarDay.parse(row.day),
  fileName: row.fileName,
  pose: PhotoPose.ofWire(row.pose),
  addedAt: row.addedAt,
);
