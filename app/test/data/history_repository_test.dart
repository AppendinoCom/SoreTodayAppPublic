import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/history_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';

import '../support/test_database.dart';
import '../support/workout_builders.dart';

void main() {
  late AppDatabase db;
  late HistoryRepository history;
  late ExerciseRepository exercises;

  setUp(() {
    db = testDatabase();
    history = HistoryRepository(db);
    exercises = ExerciseRepository(db);
  });
  tearDown(() => db.close());

  group('the training log', () {
    test(
      'comes newest first with sets in order; empty workouts stay out',
      () async {
        final workouts = WorkoutRepository(db, newId: countingIds());
        await workouts.saveAll([
          workoutOn(DateTime(2026, 1, 5), {
            'press': [
              loggedSet(80, 8),
              loggedSet(80, 7),
              loggedSet(40, 10, type: SetType.warmup),
            ],
            'curl': [loggedSet(12, 12)],
          }, id: 'old'),
          workoutOn(DateTime(2026, 1, 7), {
            'row': [loggedSet(60, 10)],
          }, id: 'new'),
        ]);
        await workouts.start(at: DateTime(2026, 1, 9));

        final log = await history.workouts();
        expect(log.map((w) => w.id), ['new', 'old']);
        final press = log[1].exercises.first;
        expect(press.exerciseId, 'press');
        expect(press.sets.map((s) => (s.type, s.index, s.weight)), [
          (SetType.warmup, 0, 40),
          (SetType.working, 0, 80),
          (SetType.working, 1, 80),
        ]);
        expect(log[1].exercises[1].exerciseId, 'curl');
      },
    );

    test(
      'deleting a workout takes its sets along and tells listeners',
      () async {
        await WorkoutRepository(db).saveAll([
          workoutOn(DateTime(2026, 1, 5), {
            'press': [loggedSet(80, 8)],
          }, id: 'gone'),
        ]);
        final changed = expectLater(history.changes(), emits(anything));
        await history.deleteWorkout('gone');
        await changed;
        expect(await history.workouts(), isEmpty);
        expect(await db.select(db.loggedSets).get(), isEmpty);
        expect(await db.select(db.workoutExercises).get(), isEmpty);
      },
    );
  });

  group('the lifter’s own exercises', () {
    const mine = Exercise(
      id: 'own.1',
      name: 'Cable Y raise',
      primaryMuscles: ['Shoulders'],
      videoUrl: 'https://youtu.be/abc',
      inputMode: SetInputMode.time,
      isCustom: true,
    );

    test('are saved with how they are measured and can be edited', () async {
      await exercises.saveCustom(mine);
      await exercises.saveCustom(
        const Exercise(id: 'own.1', name: 'Y raise', primaryMuscles: ['Delts']),
      );
      final saved = (await exercises.all())['own.1']!;
      expect((saved.name, saved.isCustom), ('Y raise', true));
      expect(saved.primaryMuscles, ['Delts']);
      expect(saved.inputMode, isNull);
      expect(saved.videoUrl, isNull);
    });

    test(
      'a program importing the same exercise keeps it the lifter’s',
      () async {
        await exercises.saveCustom(mine);
        await exercises.saveAll([const Exercise(id: 'own.1', name: 'Y raise')]);
        final saved = (await exercises.all())['own.1']!;
        expect(
          (saved.name, saved.isCustom, saved.inputMode),
          ('Y raise', true, SetInputMode.time),
        );
      },
    );

    test('an unused one is deleted with its notes', () async {
      await exercises.saveCustom(mine);
      await exercises.saveNotes([
        ExerciseNote(
          exerciseId: 'own.1',
          text: 'pin 4',
          createdAt: DateTime.utc(2026, 1, 5),
        ),
      ]);
      await exercises.deleteCustom('own.1');
      expect(await exercises.all(), isEmpty);
      expect(await exercises.notesOf({'own.1'}), isEmpty);
    });

    test('a trained one is archived, so history keeps its name', () async {
      await exercises.saveCustom(mine);
      await WorkoutRepository(db).saveAll([
        workoutOn(DateTime(2026, 1, 5), {
          'own.1': [loggedSet(5, 12)],
        }),
      ]);
      await exercises.deleteCustom('own.1');
      final kept = (await exercises.all())['own.1']!;
      expect((kept.name, kept.isArchived), ('Cable Y raise', true));
    });

    test('a program’s exercise cannot be deleted', () async {
      await exercises.saveAll([const Exercise(id: 'press', name: 'Press')]);
      await exercises.deleteCustom('press');
      expect((await exercises.all()).keys, ['press']);
    });
  });

  group('notes', () {
    test('come newest first, are edited in place and deleted', () async {
      final first = ExerciseNote(
        exerciseId: 'press',
        text: 'seat 3',
        createdAt: DateTime.utc(2026, 1, 5),
      );
      final second = ExerciseNote(
        exerciseId: 'press',
        text: 'seat 4',
        createdAt: DateTime.utc(2026, 2, 5),
      );
      await exercises.saveNotes([first, second]);
      await exercises.saveNotes([
        ExerciseNote(
          exerciseId: 'press',
          text: 'seat 5',
          createdAt: second.createdAt,
          editedAt: DateTime.utc(2026, 2, 6),
        ),
      ]);
      var notes = await exercises.notesOf({'press'});
      expect(notes.map((n) => n.text), ['seat 5', 'seat 3']);
      expect(notes.first.editedAt, DateTime.utc(2026, 2, 6));

      await exercises.deleteNote(first);
      notes = await exercises.notesOf({'press'});
      expect(notes.map((n) => n.text), ['seat 5']);
    });
  });
}
