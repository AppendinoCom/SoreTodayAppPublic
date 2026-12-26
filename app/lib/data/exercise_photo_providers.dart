import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/model/exercise.dart';
import 'exercise_photo_repository.dart';
import 'providers.dart';

/// The folder of exercise photos, in the app's documents folder; a test
/// puts a temporary one here.
final exercisePhotoFolderProvider = Provider<Future<Directory> Function()>(
  (ref) =>
      () async => Directory(
        '${(await getApplicationDocumentsDirectory()).path}/exercise_photos',
      ),
);

final exercisePhotoRepositoryProvider = Provider(
  (ref) => ExercisePhotoRepository(
    ref.watch(databaseProvider),
    ref.watch(exercisePhotoFolderProvider),
  ),
);

/// The photo's file of every exercise that has one, by exercise id, kept
/// current as they change.
final exercisePhotosProvider = StreamProvider<Map<String, File>>((ref) async* {
  ref.watch(dataEpochProvider);
  final repository = ref.watch(exercisePhotoRepositoryProvider);
  yield await repository.all();
  await for (final _ in repository.changes()) {
    yield await repository.all();
  }
});

/// The lifter's photo of [exercise]; `null` for none. Only an exercise of
/// their own can have one.
File? watchExercisePhoto(WidgetRef ref, Exercise exercise) {
  if (!exercise.isCustom) return null;
  final path = ref.watch(
    exercisePhotosProvider.select((photos) => photos.value?[exercise.id]?.path),
  );
  return path == null ? null : File(path);
}

/// Deletes the photos of exercises that are gone, now and after every
/// wholesale change of the data (a sync, an import). Called once, at the
/// start of the app.
void keepExercisePhotosTidy(ProviderContainer container) {
  Future<void> tidy() async {
    try {
      await container.read(exercisePhotoRepositoryProvider).deleteOrphans();
    } on Object catch (error) {
      // The next change or start tries again.
      debugPrint('Exercise photos not tidied: $error');
    }
  }

  container.listen(dataEpochProvider, (_, _) => tidy());
  tidy();
}
