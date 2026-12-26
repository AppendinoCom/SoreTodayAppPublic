import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/settings/wellness_prefs.dart';
import '../domain/sync/erased_part.dart';
import '../domain/wellness/readiness_answer.dart';
import 'body_providers.dart';
import 'db/app_database.dart';
import 'exercise_photo_providers.dart';
import 'exercise_photo_repository.dart';
import 'progress_photo_repository.dart';
import 'providers.dart';
import 'sync/erasure_store.dart';

final dataResetServiceProvider = Provider(
  (ref) => DataResetService(
    ref.watch(databaseProvider),
    photos: ref.watch(progressPhotoRepositoryProvider),
    exercisePhotos: ref.watch(exercisePhotoRepositoryProvider),
  ),
);

/// Deletes a lifter's data for good, on the account's server too with the
/// next sync. Either call is all or nothing.
class DataResetService {
  DataResetService(this._db, {this._photos, this._exercisePhotos});

  final AppDatabase _db;
  late final _erasures = ErasureStore(_db);

  /// Whose files go with the photos' records.
  final ProgressPhotoRepository? _photos;
  final ExercisePhotoRepository? _exercisePhotos;

  /// Deletes the training log: every workout with its sets, and the
  /// progress baselines that pointed into it. Programs, the lifter's
  /// changes to them, exercises, notes and settings stay.
  Future<void> deleteHistory() => _db.transaction(() async {
    await _db.delete(_db.loggedSets).go();
    await _db.delete(_db.workoutExercises).go();
    await _db.delete(_db.workouts).go();
    await _db.delete(_db.progressResets).go();
    await _erasures.owe({ErasedPart.history});
  });

  /// Deletes everything except the settings and the health store log,
  /// whatever tables there are, and the files of the progress and
  /// exercise photos.
  Future<void> deleteEverything() async {
    await _deleteAllRows();
    await _photos?.deleteAllFiles();
    await _exercisePhotos?.deleteAllFiles();
  }

  Future<void> _deleteAllRows() => _db.transaction(() async {
    // Tables point at each other; the check waits for the end of the
    // transaction, so the order of deleting does not matter.
    await _db.customStatement('PRAGMA defer_foreign_keys = ON');
    for (final table in _db.allTables) {
      if (table.actualTableName == _db.appSettings.actualTableName) continue;
      // Device settings of the health integration, and what it sent.
      if (table.actualTableName == _db.healthRecords.actualTableName) {
        continue;
      }
      // The account sync's own bookkeeping: the deletions go up to the
      // account like any other change.
      if (table.actualTableName.startsWith('sync_')) continue;
      await _db.delete(table).go();
    }
    // The body read from the health store went with the rest; the next
    // read starts from the beginning again.
    await (_db.delete(
      _db.healthRecords,
    )..where((r) => r.kind.equals('bodyImported'))).go();
    // A day's Readiness and its answer are kept among the settings, but
    // they are wellness data, not a setting.
    await (_db.delete(_db.appSettings)..where(
          (s) =>
              s.key.like('${ReadinessAnswers.settingsPrefix}%') |
              s.key.equals(WellnessPrefs.legacyKeyLowDayChoices),
        ))
        .go();
    await _erasures.owe({ErasedPart.everything});
  });
}
