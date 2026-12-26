import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/data_reset_service.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_library_service.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/library/equipment.dart';
import 'package:soretoday/domain/library/exercise_library.dart';
import 'package:soretoday/domain/library/exercise_matching.dart';
import 'package:soretoday/domain/library/exercise_names.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/exercise.dart';

import '../support/test_database.dart';

String _libraryText(String version, {String benchStep = 'Press.'}) =>
    jsonEncode({
      'version': version,
      'exercises': [
        {
          'id': '0025',
          'name': 'Barbell Bench Press',
          'muscles': ['Chest'],
          'secondary': ['Triceps'],
          'equipment': ['barbell'],
          'steps': ['Lie down.', benchStep],
        },
        {
          'id': '0294',
          'name': 'Dumbbell Biceps Curl',
          'muscles': ['Biceps'],
          'equipment': ['dumbbell'],
          'steps': ['Curl.'],
        },
        if (version != 'v1')
          {
            'id': '0652',
            'name': 'Pull-Up',
            'muscles': ['Lats'],
            'equipment': ['bodyweight', 'pull-up-bar'],
          },
      ],
    });

void main() {
  late AppDatabase db;
  late String text;
  late ExerciseRepository exercises;
  late ExerciseLibraryService service;

  setUp(() {
    db = testDatabase();
    text = _libraryText('v1');
    Future<LibraryMatcher> library() async =>
        LibraryMatcher(decodeExerciseLibrary(text));
    exercises = ExerciseRepository(db);
    service = ExerciseLibraryService(
      db,
      exercises,
      SettingsRepository(db),
      library,
    );
  });
  tearDown(() => db.close());

  test('the first start brings the whole library in', () async {
    expect(await service.sync(), isTrue);
    final all = await exercises.all();
    expect(all.keys, ['lib.0025', 'lib.0294']);
    final bench = all['lib.0025']!;
    expect(bench.source, ExerciseSource.library);
    expect(bench.primaryMuscles, [Muscle.chest]);
    expect(bench.equipment, [Equipment.barbell]);
    expect(bench.instructions, ['Lie down.', 'Press.']);
    expect((await SettingsRepository(db).all())[libraryVersionKey], 'v1');
  });

  test('a program exercise is paired by the names decided by hand', () async {
    // A v2 program imported by the lifter carries the names of the
    // built-in one; the names file pairs them as the build does.
    final library = LibraryMatcher(decodeExerciseLibrary(text));
    final names = ExerciseNameMatcher(
      library,
      links: const {
        'Flat DB Curl': ExerciseLink('0294'),
        'Bench Press (Heavy)': ExerciseLink.none(),
      },
    );
    final byNames = ExerciseLibraryService(
      db,
      exercises,
      SettingsRepository(db),
      () async => library,
      names: () async => names,
    );
    await exercises.saveAll(const [
      Exercise(id: 'flat-db-curl', name: 'Flat DB Curl'),
      Exercise(id: 'bench-press-heavy', name: 'Bench Press (Heavy)'),
    ]);
    await byNames.sync();
    final all = await exercises.all();
    expect(all['flat-db-curl']!.libraryId, '0294');
    expect(all['flat-db-curl']!.instructions, ['Curl.']);
    // Decided as "none": not paired, though the library's names would.
    expect(all['bench-press-heavy']!.libraryId, isNull);
    expect(library.match('Bench Press (Heavy)'), isNotNull);
  });

  test('a second start writes nothing', () async {
    await service.sync();
    expect(await service.sync(), isFalse);
    expect(await exercises.all(), hasLength(2));
  });

  test(
    'a new version updates the library and keeps the lifter’s link',
    () async {
      await service.sync();
      await exercises.setVideoUrl('lib.0025', 'https://youtu.be/abcdefghijk');

      text = _libraryText('v2', benchStep: 'Press hard.');
      expect(await service.sync(), isTrue);
      final all = await exercises.all();
      expect(all.keys, containsAll(['lib.0025', 'lib.0294', 'lib.0652']));
      final bench = all['lib.0025']!;
      expect(bench.instructions.last, 'Press hard.');
      expect(bench.videoUrl, 'https://youtu.be/abcdefghijk');
      expect((await SettingsRepository(db).all())[libraryVersionKey], 'v2');
      expect(await service.sync(), isFalse);
    },
  );

  test('exercises a program brought before are matched, not doubled', () async {
    await exercises.saveAll(const [
      Exercise(
        id: 'bench-press',
        name: 'Bench Press',
        videoUrl: 'https://youtu.be/dQw4w9WgXcQ',
        note: 'Pause on the chest.',
      ),
      Exercise(id: 'bayesian', name: 'Bayesian Cable Curl'),
    ]);
    await service.sync();
    final all = await exercises.all();
    final bench = all['bench-press']!;
    expect(bench.source, ExerciseSource.program);
    expect(bench.libraryId, '0025');
    expect(bench.primaryMuscles, [Muscle.chest]);
    expect(bench.equipment, [Equipment.barbell]);
    expect(bench.instructions, hasLength(2));
    expect(bench.videoUrl, 'https://youtu.be/dQw4w9WgXcQ');
    expect(bench.note, 'Pause on the chest.');
    expect(all['bayesian']!.libraryId, isNull);
  });

  test(
    'an exercise a program brings later is matched at the next sync',
    () async {
      await service.sync();
      const curl = Exercise(id: 'db-bicep-curl', name: 'DB Bicep Curl');
      await exercises.saveAll(const [curl]);
      expect(await service.sync(), isTrue);
      final matched = (await exercises.all())['db-bicep-curl']!;
      expect(matched.libraryId, '0294');
      expect(matched.equipment, [Equipment.dumbbell]);
      expect(matched.source, ExerciseSource.program);
      expect(await service.sync(), isFalse);

      // The program is imported again: the match comes back.
      await exercises.saveAll(const [curl]);
      expect(await service.sync(), isTrue);
      final again = (await exercises.all())['db-bicep-curl']!;
      expect(again.libraryId, '0294');
      expect(again.instructions, ['Curl.']);
      expect(again.equipment, [Equipment.dumbbell]);
    },
  );

  test('the lifter’s own exercise stays as it is', () async {
    await exercises.saveCustom(
      const Exercise(id: 'own.1', name: 'Barbell Bench Press'),
    );
    await service.sync();
    final own = (await exercises.all())['own.1']!;
    expect((own.source, own.libraryId), (ExerciseSource.own, null));
    expect(own.equipment, isEmpty);
  });

  test('after "delete everything" the library comes back', () async {
    await service.sync();
    await DataResetService(db).deleteEverything();
    expect(await exercises.all(), isEmpty);
    expect(await service.sync(), isTrue);
    expect(await exercises.all(), hasLength(2));
  });

  test('a library that cannot be read does not stop the app', () async {
    text = 'not json';
    expect(await service.syncQuietly(), isFalse);
  });

  test('the bundled library is whole and speaks the app’s vocabulary', () {
    final source = File(exerciseLibraryAsset).readAsStringSync();
    final library = decodeExerciseLibrary(source);
    expect(library.entries.length, greaterThan(1200));
    expect(library.byId, hasLength(library.entries.length));
    final names = {for (final entry in library.entries) entry.name};
    expect(names, hasLength(library.entries.length));
    for (final entry in library.entries) {
      expect(entry.primaryMuscles, isNotEmpty, reason: entry.name);
      for (final muscle in [
        ...entry.primaryMuscles,
        ...entry.secondaryMuscles,
      ]) {
        expect(muscleVocabulary, contains(muscle), reason: entry.name);
      }
      expect(entry.equipment, isNotEmpty, reason: entry.name);
      expect(entry.equipment.every(Equipment.isKnown), isTrue);
      expect(entry.steps, isNotEmpty, reason: entry.name);
    }
    // Text only: no picture, no animation, no link to one.
    expect(source, isNot(contains('.gif')));
    expect(source, isNot(contains('.jpg')));
    expect(source, isNot(contains('http')));
  });
}
