import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/data_reset_service.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_photo_repository.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/exercise.dart';

import '../support/test_database.dart';
import '../support/workout_builders.dart';

const _raise = Exercise(id: 'own.raise', name: 'Y raise', isCustom: true);
const _press = Exercise(id: 'own.press', name: 'Old press', isCustom: true);

/// One photo at most of each of the lifter's own exercises, its file gone
/// with whatever makes it needless.
void main() {
  late AppDatabase db;
  late Directory temp;
  late Directory folder;
  late ExercisePhotoRepository photos;
  final addedAt = DateTime(2026, 12, 25, 10);

  setUp(() async {
    db = testDatabase();
    temp = await Directory.systemTemp.createTemp('exercise_photos_test');
    folder = Directory('${temp.path}/exercise_photos');
    photos = ExercisePhotoRepository(db, () async => folder);
    await ExerciseRepository(db).saveCustom(_raise);
    await ExerciseRepository(db).saveCustom(_press);
  });
  tearDown(() async {
    await db.close();
    await temp.delete(recursive: true);
  });

  Future<File> shot(String text) =>
      File('${temp.path}/shot.JPG').writeAsString(text);
  Future<void> save(String id, String text) async =>
      photos.save(id, await shot(text), addedAt: addedAt);
  Iterable<String> kept() => folder.existsSync()
      ? folder.listSync().cast<File>().map((file) => file.readAsStringSync())
      : const [];

  test('the app keeps its own copy, one for each exercise', () async {
    await save(_raise.id, 'first');
    await save(_press.id, 'press');
    final first = (await photos.all())[_raise.id]!;
    expect(first.path, startsWith(folder.path));
    expect(first.path, endsWith('.jpg'));

    await save(_raise.id, 'second');
    final second = (await photos.all())[_raise.id]!;
    expect(second.readAsStringSync(), 'second');
    // Another name, so a picture still in memory is not shown for it.
    expect(second.path, isNot(first.path));
    expect(kept(), unorderedEquals(['second', 'press']));
  });

  test('without photos the folder is not even asked for', () async {
    final none = ExercisePhotoRepository(
      db,
      () => throw StateError('no documents folder'),
    );
    expect(await none.all(), isEmpty);
    await none.delete(_raise.id);
    await none.deleteOrphans();
    await none.deleteAllFiles();
  });

  test('a removed photo takes its file with it', () async {
    await save(_raise.id, 'raise');
    await photos.delete(_raise.id);
    expect(await photos.all(), isEmpty);
    expect(kept(), isEmpty);
  });

  test('a deleted exercise loses its photo, a trained one keeps it', () async {
    await save(_raise.id, 'raise');
    await save(_press.id, 'press');
    await WorkoutRepository(db).saveAll([
      workoutOn(DateTime(2026, 12, 1), {
        _press.id: [loggedSet(60, 8)],
      }),
    ]);
    for (final exercise in [_raise, _press]) {
      await ExerciseRepository(db).deleteCustom(exercise.id);
    }
    await photos.deleteOrphans();

    expect((await photos.all()).keys, [_press.id]);
    expect(kept(), ['press']);
  });

  test('deleting everything deletes the files', () async {
    await save(_raise.id, 'raise');
    await DataResetService(db, exercisePhotos: photos).deleteEverything();
    expect(await photos.all(), isEmpty);
    expect(kept(), isEmpty);
  });
}
