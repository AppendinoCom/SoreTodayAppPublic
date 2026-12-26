import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../domain/body/measurement.dart';
import '../domain/body/progress_photo.dart';
import 'body_measurement_repository.dart';
import 'progress_photo_repository.dart';
import 'providers.dart';

final bodyMeasurementRepositoryProvider = Provider(
  (ref) => BodyMeasurementRepository(ref.watch(databaseProvider)),
);

/// Makes the id of a new measurement or photo; a test puts its own here.
final bodyIdProvider = Provider<String Function(String prefix)>(
  (ref) =>
      (prefix) => '$prefix-${const Uuid().v7()}',
);

/// Every measurement, oldest first, kept current as they change.
final measurementsProvider = StreamProvider<List<Measurement>>((ref) async* {
  ref.watch(dataEpochProvider);
  final repository = ref.watch(bodyMeasurementRepositoryProvider);
  yield await repository.all();
  await for (final _ in repository.changes()) {
    yield await repository.all();
  }
});

/// The folder of progress photos, in the app's documents folder; a test
/// puts a temporary one here.
final progressPhotoFolderProvider = Provider<Future<Directory> Function()>(
  (ref) =>
      () async => Directory(
        '${(await getApplicationDocumentsDirectory()).path}/progress_photos',
      ),
);

final progressPhotoRepositoryProvider = Provider(
  (ref) => ProgressPhotoRepository(
    ref.watch(databaseProvider),
    ref.watch(progressPhotoFolderProvider),
  ),
);

/// Every progress photo by day, latest day first.
final photoDaysProvider = StreamProvider<List<PhotoDay>>((ref) async* {
  ref.watch(dataEpochProvider);
  final repository = ref.watch(progressPhotoRepositoryProvider);
  yield photosByDay(await repository.all());
  await for (final _ in repository.changes()) {
    yield photosByDay(await repository.all());
  }
});
