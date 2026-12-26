import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/import/foreign_exercises.dart';
import 'package:soretoday/domain/import/foreign_history.dart';
import 'package:soretoday/domain/import/foreign_import.dart';
import 'package:soretoday/domain/import/foreign_names.dart';
import 'package:soretoday/domain/import/foreign_reader.dart';
import 'package:soretoday/domain/library/equipment.dart';
import 'package:soretoday/domain/library/exercise_library.dart';
import 'package:soretoday/domain/library/exercise_matching.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/slot.dart';

import 'foreign_samples.dart';

final _library = ExerciseLibrary(
  version: 't',
  entries: const [
    LibraryEntry(id: '0025', name: 'Barbell Bench Press'),
    LibraryEntry(id: '0043', name: 'Barbell Full Squat'),
    LibraryEntry(id: '0652', name: 'Pull-Up'),
    LibraryEntry(id: '0685', name: 'Run'),
    LibraryEntry(id: '0686', name: 'Run (Equipment)'),
    LibraryEntry(id: '0032', name: 'Barbell Deadlift'),
  ],
);

final _matcher = ForeignNameMatcher(LibraryMatcher(_library));

ForeignImport _convert(
  String text, {
  ForeignFormat format = ForeignFormat.hevy,
  Map<String, Exercise> existing = const {},
  Map<String, String> picked = const {},
}) => convertForeignHistory(
  readForeignHistory(format, text),
  matcher: _matcher,
  existing: existing,
  picked: picked,
);

void main() {
  group('names', () {
    test('library names, aliases and a name with a remark are matched', () {
      final import = _convert(hevyKg);
      final byName = import.names.byName;
      expect(byName['Bench Press (Barbell)']!.exerciseId, 'lib.0025');
      expect(byName['Running']!.exerciseId, 'lib.0685');
      expect(byName['Bench Press (Barbell)']!.origin, NameOrigin.matched);
      expect(import.matchedCount, 2);
      expect(
        _convert(hevyLb).names.byName['Squat (Barbell)']!.exerciseId,
        'lib.0043',
      );
      expect(_matcher.match('Pull Up (Bodyweight)')?.id, '0652');
    });

    test('what is not found becomes the lifter\'s own exercise', () {
      final import = _convert(hevyKg);
      expect(
        [for (final n in import.unmatched) n.name],
        ['Plank', 'Zercher Hold, Heavy'],
      );
      expect(import.createdCount, 2);
      final plank = import.names.newExercises.firstWhere(
        (e) => e.name == 'Plank',
      );
      expect(plank.source, ExerciseSource.own);
      expect(plank.isCustom, isTrue);
      expect(plank.inputMode, SetInputMode.time);
      expect(plank.id, importedExerciseId('plank'));
    });

    test('a new exercise takes the category and the equipment of its name', () {
      final fitNotes = _convert(
        fitNotesAndroid,
        format: ForeignFormat.fitNotes,
      );
      final knee = fitNotes.names.newExercises.firstWhere(
        (e) => e.name == 'Hanging Knee Raise',
      );
      expect(knee.primaryMuscles, ['Abs']);
      final strong = _convert(strongOld, format: ForeignFormat.strong);
      final press = strong.names.newExercises.firstWhere(
        (e) => e.name == 'Overhead Press (Barbell)',
      );
      expect(press.equipment, [Equipment.barbell]);
    });

    test('the lifter\'s own exercise of the same name comes first', () {
      const own = Exercise(id: 'mine', name: 'plank', isCustom: true);
      const deleted = Exercise(
        id: 'gone',
        name: 'Zercher hold heavy',
        isCustom: true,
        isArchived: true,
      );
      final import = _convert(
        hevyKg,
        existing: {own.id: own, deleted.id: deleted},
      );
      expect(import.names.byName['Plank']!.exerciseId, 'mine');
      expect(import.names.byName['Plank']!.origin, NameOrigin.matched);
      expect(import.createdCount, 1);
    });

    test('a picked exercise wins and two names may become one', () {
      final import = _convert(
        hevyKg,
        picked: {'Plank': 'lib.0025', 'Zercher Hold, Heavy': 'lib.0025'},
      );
      expect(import.names.byName['Plank']!.origin, NameOrigin.picked);
      expect(import.createdCount, 0);
      final push = import.workouts.first;
      expect(push.exercises, hasLength(1));
      expect(push.exercises.single.sets, hasLength(6));
      expect(push.plan!.slots.single.exerciseId, 'lib.0025');
    });

    test('a library exercise missing from the database is brought in', () {
      final import = _convert(hevyKg);
      expect(
        {for (final e in import.names.libraryExercises) e.id},
        {'lib.0025', 'lib.0685'},
      );
      final present = _convert(
        hevyKg,
        existing: {'lib.0025': _library.entries.first.toExercise()},
      );
      expect(
        [for (final e in present.names.libraryExercises) e.id],
        ['lib.0685'],
      );
    });
  });

  group('workouts', () {
    test(
      'free workouts named after the file, with a plan of what was done',
      () {
        final import = _convert(hevyKg);
        final push = import.workouts.first;
        expect(push.isFree, isTrue);
        expect(push.name, 'Push Day');
        expect(push.startedAt, DateTime(2024, 3, 7, 18, 20));
        expect(push.completedAt, DateTime(2024, 3, 7, 19, 35));
        final bench = push.plan!.slots.first;
        expect(
          [for (final s in bench.sets) s.type],
          [SetType.warmup, SetType.working, SetType.working, SetType.drop],
        );
        expect(push.exercises.first.slotId, bench.id);
        expect(push.plan!.slots[1].inputMode, SetInputMode.time);
      },
    );

    test('sets are counted by kind; effort only where the file rates it', () {
      final bench = _convert(hevyKg).workouts.first.exercises.first.sets;
      expect(
        [for (final s in bench) (s.type, s.index)],
        [
          (SetType.warmup, 0),
          (SetType.working, 0),
          (SetType.working, 1),
          (SetType.drop, 0),
        ],
      );
      expect([for (final s in bench) s.rir], [null, 1.5, 0, null]);
      expect(bench[1].weight, 100);
      expect(bench[1].reps, 5);
    });

    test('a workout without a finish ends when it started', () {
      final day = _convert(
        fitNotesAndroid,
        format: ForeignFormat.fitNotes,
      ).workouts.first;
      expect(day.completedAt, day.startedAt);
      expect(day.name, isNull);
    });

    test('the same file gives the same ids every time', () {
      final first = _convert(hevyKg);
      final again = _convert(hevyKg);
      expect(
        [for (final w in again.workouts) w.id],
        [for (final w in first.workouts) w.id],
      );
      expect(again.workouts.first.toJson(), first.workouts.first.toJson());
      expect(first.workouts.first.id, startsWith('import.'));
      final other = _convert(hevyLb);
      expect(other.workouts.single.id, isNot(first.workouts.first.id));
    });

    test('counts sets and days for the preview', () {
      final import = _convert(hevyKg);
      expect(import.setCount, 7);
      expect(import.firstDay, DateTime(2024, 3, 7, 18, 20));
      expect(import.lastDay, DateTime(2024, 3, 9, 7, 5));
    });

    test('a run keeps its distance and time and is logged by distance', () {
      final import = _convert(hevyKg);
      final run = import.workouts.last;
      final done = run.exercises.single;
      expect((done.sets.single.meters, done.sets.single.seconds), (5200, 1800));
      expect(run.plan!.slots.single.inputMode, SetInputMode.distance);
      final made = import.names.newExercises
          .where((e) => e.id == done.exerciseId)
          .firstOrNull;
      if (made != null) expect(made.inputMode, SetInputMode.distance);
    });
  });

  test('notes: the workout note goes with the first exercise', () {
    final import = _convert(strongOld, format: ForeignFormat.strong);
    final notes = import.notes;
    expect(notes, hasLength(1));
    expect(notes.single.text, 'Gym was busy\nGrindy');
    expect(notes.single.createdAt, DateTime(2023, 1, 15, 8, 30));
    expect(
      notes.single.exerciseId,
      importedExerciseId('Overhead Press (Barbell)'),
    );
    final hevy = _convert(hevyKg).notes;
    expect(hevy.single.text, 'Felt strong\nPause on chest');
  });
}
