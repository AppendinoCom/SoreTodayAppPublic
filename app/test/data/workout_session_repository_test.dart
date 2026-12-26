import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/workout_exercise_notes.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/data/workout_session_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';

import '../support/test_database.dart';

final _start = DateTime.utc(2026, 12, 5, 9);

LoggedSet _set(
  int index, {
  SetType type = SetType.working,
  num? weight = 50,
  int? seconds,
}) => LoggedSet(
  type: type,
  index: index,
  loggedAt: _start,
  weight: weight,
  reps: 8,
  seconds: seconds,
);

void main() {
  late AppDatabase db;
  late WorkoutRepository workouts;
  late WorkoutSessionRepository session;
  late String id;

  setUp(() async {
    db = testDatabase();
    final ids = countingIds();
    workouts = WorkoutRepository(db, newId: ids);
    session = WorkoutSessionRepository(db, newId: ids);
    id = (await workouts.start(at: _start)).id;
  });
  tearDown(() => db.close());

  Future<List<WorkoutExercise>> exercises() async =>
      (await workouts.find(id))!.exercises;

  Future<void> log(String exercise, LoggedSet set, {String? slot}) =>
      workouts.logSet(id, exerciseId: exercise, slotId: slot, set: set);

  test('a hold keeps the seconds it was held', () async {
    await log('plank', _set(0, type: SetType.hold, weight: null, seconds: 30));
    final hold = (await exercises()).single.sets.single;
    expect((hold.type, hold.seconds, hold.weight), (SetType.hold, 30, null));
  });

  group('skipping', () {
    test('an exercise can be passed on before anything is logged', () async {
      await session.setSkipped(
        id,
        exerciseId: 'press',
        slotId: 's.press',
        isSkipped: true,
      );
      final press = (await exercises()).single;
      expect(
        (press.exerciseId, press.slotId, press.isSkipped),
        ('press', 's.press', true),
      );
      expect(press.sets, isEmpty);

      await session.setSkipped(
        id,
        exerciseId: 'press',
        slotId: 's.press',
        isSkipped: false,
      );
      expect((await exercises()).single.isSkipped, isFalse);
    });

    test('logging a set takes the exercise up again', () async {
      await session.setSkipped(id, exerciseId: 'press', isSkipped: true);
      await log('press', _set(0));
      final press = (await exercises()).single;
      expect((press.isSkipped, press.sets.length), (false, 1));
    });

    test('a skipped exercise stays when its last set is taken back', () async {
      await log('press', _set(0));
      await session.setSkipped(id, exerciseId: 'press', isSkipped: true);
      await workouts.removeSet(
        id,
        exerciseId: 'press',
        type: SetType.working,
        index: 0,
      );
      expect((await exercises()).single.isSkipped, isTrue);
    });

    test('a skipped exercise is not what was done last time', () async {
      await session.setSkipped(id, exerciseId: 'press', isSkipped: true);
      final previous = await workouts.previousPerformances({
        'press',
      }, before: _start.add(const Duration(days: 1)));
      expect(previous, isEmpty);
    });
  });

  group('completing early', () {
    final at = DateTime.utc(2026, 12, 5, 9, 40);

    test('marks the exercise and keeps only what was logged', () async {
      await log('press', _set(0), slot: 's.press');
      await log('press', _set(1), slot: 's.press');
      await session.setCompletedAt(
        id,
        exerciseId: 'press',
        slotId: 's.press',
        completedAt: at,
      );
      final press = (await exercises()).single;
      expect(press.completedAt, at);
      expect(press.sets, hasLength(2));
    });

    test('reopening clears the mark', () async {
      await log('press', _set(0));
      await session.setCompletedAt(id, exerciseId: 'press', completedAt: at);
      await session.setCompletedAt(id, exerciseId: 'press', completedAt: null);
      expect((await exercises()).single.completedAt, isNull);
    });

    test('a set logged after it keeps the exercise completed', () async {
      await log('press', _set(0));
      await session.setCompletedAt(id, exerciseId: 'press', completedAt: at);
      await log('press', _set(1));
      expect((await exercises()).single.completedAt, at);
    });

    test('a reset forgets it with the sets', () async {
      await log('press', _set(0));
      await session.setCompletedAt(id, exerciseId: 'press', completedAt: at);
      await session.resetExercise(id, exerciseId: 'press', keepExercise: true);
      final press = (await exercises()).single;
      expect(press.completedAt, isNull);
      expect(press.sets, isEmpty);
    });

    Future<void> untick(int index) => workouts.removeSet(
      id,
      exerciseId: 'press',
      type: SetType.working,
      index: index,
    );

    test('unticking only some of its sets keeps the mark', () async {
      await log('press', _set(0));
      await log('press', _set(1));
      await session.setCompletedAt(id, exerciseId: 'press', completedAt: at);
      await untick(1);
      final press = (await exercises()).single;
      expect(press.completedAt, at);
      expect(press.sets, hasLength(1));
    });

    test('unticking its last set makes it unfinished again', () async {
      await log('press', _set(0));
      await log('press', _set(1));
      await session.setCompletedAt(id, exerciseId: 'press', completedAt: at);
      await untick(0);
      await untick(1);
      // Nothing of it is left to remember: as if it was never touched.
      expect(await exercises(), isEmpty);
    });

    test('a row kept for other reasons loses only the mark', () async {
      await log('press', _set(0));
      await session.setExtraSets(
        id,
        exerciseId: 'press',
        extraSets: {SetType.working: 1},
      );
      await session.setCompletedAt(id, exerciseId: 'press', completedAt: at);
      await untick(0);
      final press = (await exercises()).single;
      expect(press.completedAt, isNull);
      expect(press.extraSets, {SetType.working: 1});
    });
  });

  test('added sets are kept per kind of set', () async {
    await session.setExtraSets(
      id,
      exerciseId: 'press',
      slotId: 's.press',
      extraSets: {SetType.working: 1, SetType.myoRep: 2},
    );
    expect((await exercises()).single.extraSets, {
      SetType.working: 1,
      SetType.myoRep: 2,
    });
    await session.setExtraSets(
      id,
      exerciseId: 'press',
      slotId: 's.press',
      extraSets: const {},
    );
    expect((await exercises()).single.extraSets, isEmpty);
  });

  group('resetting an exercise', () {
    setUp(() async {
      await log('press', _set(0), slot: 's.press');
      await log('press', _set(1), slot: 's.press');
      await log('curl', _set(0), slot: 's.curl');
    });

    test('forgets what was logged of it and nothing else', () async {
      await session.resetExercise(id, exerciseId: 'press', slotId: 's.press');
      final left = await exercises();
      expect(left.single.exerciseId, 'curl');
      expect(await db.select(db.loggedSets).get(), hasLength(1));
    });

    test('can keep the row of an exercise swapped in', () async {
      await session.setSkipped(
        id,
        exerciseId: 'press',
        slotId: 's.press',
        isSkipped: true,
      );
      await session.resetExercise(
        id,
        exerciseId: 'press',
        slotId: 's.press',
        keepExercise: true,
      );
      final press = (await exercises()).firstWhere(
        (exercise) => exercise.exerciseId == 'press',
      );
      expect(press.sets, isEmpty);
      expect(press.isSkipped, isFalse);
    });
  });

  group('the exercise of a slot', () {
    Future<List<(String, int)>> slotRows() async => [
      for (final exercise in await exercises())
        if (exercise.slotId == 's.press')
          (exercise.exerciseId, exercise.sets.length),
    ];

    test('a swap before any set leaves only the new exercise', () async {
      await session.setSlotExercise(
        id,
        slotId: 's.press',
        exerciseId: 'dip',
        isPlanned: false,
      );
      expect(await slotRows(), [('dip', 0)]);

      // Another swap replaces the empty row instead of piling up.
      await session.setSlotExercise(
        id,
        slotId: 's.press',
        exerciseId: 'fly',
        isPlanned: false,
      );
      expect(await slotRows(), [('fly', 0)]);
    });

    test('going back to the planned exercise needs no row', () async {
      await session.setSlotExercise(
        id,
        slotId: 's.press',
        exerciseId: 'dip',
        isPlanned: false,
      );
      await session.setSlotExercise(
        id,
        slotId: 's.press',
        exerciseId: 'press',
        isPlanned: true,
      );
      expect(await slotRows(), isEmpty);
    });

    test(
      'what was logged before a swap stays, the new one comes last',
      () async {
        await log('press', _set(0), slot: 's.press');
        await session.setSlotExercise(
          id,
          slotId: 's.press',
          exerciseId: 'dip',
          isPlanned: false,
        );
        expect(await slotRows(), [('press', 1), ('dip', 0)]);

        // Back to the planned exercise: its row moves behind the other.
        await log('dip', _set(0), slot: 's.press');
        await session.setSlotExercise(
          id,
          slotId: 's.press',
          exerciseId: 'press',
          isPlanned: true,
        );
        expect(await slotRows(), [('dip', 1), ('press', 1)]);
      },
    );
  });

  test('starting over empties the workout and opens it again', () async {
    await log('press', _set(0));
    await session.setSkipped(id, exerciseId: 'curl', isSkipped: true);
    await workouts.setCompleted(id, _start.add(const Duration(hours: 1)));
    await session.reset(id);
    final workout = (await workouts.find(id))!;
    expect(workout.exercises, isEmpty);
    expect(workout.completedAt, isNull);
    expect(workout.startedAt, _start);
    expect(await db.select(db.loggedSets).get(), isEmpty);
  });

  test('the rest taken is written to its set, if it is still there', () async {
    await log('press', _set(0), slot: 's.press');
    Future<void> rest(int index) => session.setRestTaken(
      id,
      exerciseId: 'press',
      slotId: 's.press',
      type: SetType.working,
      index: index,
      seconds: 95,
    );
    await rest(0);
    await rest(4);
    await session.setRestTaken(
      id,
      exerciseId: 'gone',
      type: SetType.working,
      index: 0,
      seconds: 95,
    );
    expect((await exercises()).single.sets.single.restSecondsActual, 95);
  });

  test('the best weight before a workout leaves warm-ups aside', () async {
    await workouts.saveAll([
      Workout(
        id: 'old',
        startedAt: _start.subtract(const Duration(days: 7)),
        exercises: [
          WorkoutExercise(
            exerciseId: 'press',
            sets: [
              _set(0, type: SetType.warmup, weight: 90),
              _set(0, weight: 60),
              _set(1, weight: 62.5),
            ],
          ),
        ],
      ),
      Workout(
        id: 'later',
        startedAt: _start.add(const Duration(days: 7)),
        exercises: [
          WorkoutExercise(exerciseId: 'press', sets: [_set(0, weight: 100)]),
        ],
      ),
    ]);
    await log('press', _set(0, weight: 70));
    final best = await session.bestWeights(
      {'press', 'curl'},
      before: _start,
      exceptWorkoutId: id,
    );
    expect(best, {'press': 62.5});
  });

  test('notes read newest first and can be removed', () async {
    final notes = WorkoutExerciseNotes(db);
    ExerciseNote note(String exercise, int day, String text) => ExerciseNote(
      exerciseId: exercise,
      text: text,
      createdAt: DateTime.utc(2026, 12, day),
    );
    await ExerciseRepository(db).saveNotes([
      note('press', 1, 'old'),
      note('press', 3, 'new'),
      note('curl', 2, 'other'),
    ]);
    var read = await notes.of({'press', 'row'});
    expect(read.keys, ['press']);
    expect([for (final n in read['press']!) n.text], ['new', 'old']);

    await notes.delete(read['press']!.first);
    read = await notes.of({'press', 'curl'});
    expect([for (final n in read['press']!) n.text], ['old']);
    expect(read['curl'], hasLength(1));
  });
}
