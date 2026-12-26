import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/slot_change.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/run/program_run.dart';

import '../support/test_database.dart';

Program _program(String id, String name) => Program(
  id: id,
  name: name,
  days: [
    Routine(
      id: 'd1',
      name: 'Upper',
      slots: [Slot(id: 'd1.press', exerciseId: 'press')],
    ),
  ],
);

Workout _workout(String id, String programId, int cycle, int day) => Workout(
  id: id,
  startedAt: DateTime.utc(2026, 1, day, 10),
  completedAt: DateTime.utc(2026, 1, day, 11),
  position: ProgramPosition(
    programId: programId,
    cycle: cycle,
    weekNumber: 1,
    dayId: 'd1',
  ),
  exercises: [
    WorkoutExercise(
      exerciseId: 'press',
      slotId: 'd1.press',
      sets: [
        for (var index = 0; index < 2; index++)
          LoggedSet(
            type: SetType.working,
            index: index,
            loggedAt: DateTime.utc(2026, 1, day, 10, index),
            weight: 50,
            reps: 8,
          ),
      ],
    ),
  ],
);

void main() {
  late AppDatabase db;
  late ProgramRepository programs;
  late WorkoutRepository workouts;
  final at = DateTime.utc(2026, 12, 5);

  setUp(() async {
    db = testDatabase();
    programs = ProgramRepository(db, newId: countingIds());
    workouts = WorkoutRepository(db, newId: countingIds());
    await programs.save(_program('a', 'Alpha'));
    await programs.save(_program('b', 'beta'));
    await programs.save(_program('c', 'Gamma'));
    await programs.activate('b', cycle: 2, at: at);
  });
  tearDown(() => db.close());

  // The web and coaches start a run for a day (`started_at`); the app
  // ignored it and offered the program at once (2026-12-21).
  test(
    'a run started for a later day waits until then; Start now begins it',
    () async {
      await programs.activate('c', cycle: 1, at: DateTime(2026, 12, 28, 0, 0));
      final waiting = (await programs.activeRun(
        now: DateTime(2026, 12, 21, 9),
      ))!;
      expect(waiting.startsOn, DateTime(2026, 12, 28));
      expect(waiting.isPaused, isTrue);
      expect(waiting.pausedAt, isNull);

      final onTheDay = (await programs.activeRun(
        now: DateTime(2026, 12, 28, 7),
      ))!;
      expect(onTheDay.startsOn, isNull);
      expect(onTheDay.isPaused, isFalse);

      await programs.startNow('c', DateTime(2026, 12, 21, 9));
      final started = (await programs.activeRun(
        now: DateTime(2026, 12, 21, 9),
      ))!;
      expect(started.isPaused, isFalse);
    },
  );

  test('lists the library with the active program first', () async {
    await workouts.saveAll([
      _workout('w1', 'b', 1, 5),
      _workout('w2', 'b', 2, 7),
    ]);
    final library = await programs.library();
    expect(
      [for (final entry in library) (entry.program.name, entry.isActive)],
      [('beta', true), ('Alpha', false), ('Gamma', false)],
    );
    expect(library.first.cycle, 2);
    expect(library.first.workoutCount, 2);
    expect(library[1].cycle, isNull);
    expect(library[1].workoutCount, 0);
  });

  test('switching keeps the cycle each program was left in', () async {
    await programs.switchTo('a', at: at);
    var run = await programs.activeRun();
    expect((run!.program.id, run.cycle), ('a', 1));

    await programs.switchTo('b', at: at);
    run = await programs.activeRun();
    expect((run!.program.id, run.cycle), ('b', 2));
  });

  test('pauses and resumes the run', () async {
    await programs.setPaused('b', at);
    expect((await programs.activeRun())!.pausedAt, at);
    await programs.setPaused('b', null);
    expect((await programs.activeRun())!.isPaused, isFalse);
  });

  test('"up next" is kept until the cycle changes', () async {
    await programs.setPointer(
      'b',
      RunPointer(weekNumber: 1, dayId: 'd1', setAt: at),
    );
    final pointer = (await programs.activeRun())!.pointer!;
    expect((pointer.weekNumber, pointer.dayId, pointer.setAt), (1, 'd1', at));

    await programs.setCycle('b', 3);
    final run = await programs.activeRun();
    expect(run!.cycle, 3);
    expect(run.pointer, isNull);
  });

  test('restarting a cycle deletes its workouts and nothing else', () async {
    await workouts.saveAll([
      _workout('w1', 'b', 1, 5),
      _workout('w2', 'b', 2, 7),
      _workout('w3', 'b', 2, 9),
      _workout('w4', 'a', 2, 9),
    ]);
    expect(await programs.loggedCycles('b'), unorderedEquals([1, 2]));

    expect(await programs.deleteCycleWorkouts('b', 2), 2);
    expect(await programs.loggedCycles('b'), [1]);
    expect(await workouts.find('w4'), isNotNull);
    expect(await db.select(db.loggedSets).get(), hasLength(4));
  });

  test('the workout finished last comes with its set count', () async {
    expect(await programs.latestFinishedWorkout(), isNull);
    await workouts.saveAll([
      _workout('w1', 'b', 1, 5),
      _workout('w2', 'a', 1, 9),
    ]);
    await workouts.start(at: at);
    final latest = await programs.latestFinishedWorkout();
    expect(latest!.workout.id, 'w2');
    expect(latest.setCount, 2);
  });

  test('a program is deleted with its run and changes, not its log', () async {
    await programs.switchTo('a', at: at);
    await programs.replaceChanges('b', const [
      SlotChange(slotId: 'd1.press', cycle: 1, weekNumber: 1, dayId: 'd1'),
    ]);
    await workouts.saveAll([_workout('w1', 'b', 1, 5)]);

    await programs.delete('b');
    expect(
      [for (final entry in await programs.library()) entry.program.id],
      ['a', 'c'],
    );
    expect(await db.select(db.slotChanges).get(), isEmpty);
    expect(await workouts.find('w1'), isNotNull);
  });

  test('the program in use cannot be deleted', () async {
    await expectLater(programs.delete('b'), throwsA(isA<ProgramIsActive>()));
    expect(await programs.activeRun(), isNotNull);
  });

  group('editing', () {
    final edited = Program(
      id: 'p',
      name: 'P edited',
      days: [
        const Routine(id: 'd1', name: 'Upper body'),
        Routine(
          id: 'd2',
          name: 'Lower',
          slots: [Slot(id: 'd2.squat', exerciseId: 'squat')],
        ),
      ],
    );
    const swap = SlotChange(
      slotId: 'd2.squat',
      cycle: 2,
      weekNumber: 1,
      dayId: 'd2',
      patch: {'exercise': 'leg-press'},
    );

    test('an imported program is opened with the version it came as', () async {
      await programs.save(_program('p', 'P'));
      await programs.activate('p', cycle: 2, at: at);
      final opened = (await programs.forEditing('p'))!;
      expect((opened.cycle, opened.isActive), (2, true));
      expect(opened.changes, isEmpty);
      expect(opened.program.toJson(), _program('p', 'P').toJson());
      expect(opened.imported!.toJson(), opened.program.toJson());
      expect(await programs.forEditing('nope'), isNull);
    });

    test(
      'an edit is saved with its swaps and keeps the imported version',
      () async {
        await programs.save(_program('p', 'P'));
        await programs.saveEdited(edited, [swap]);
        final opened = (await programs.forEditing('p'))!;
        expect(opened.program.toJson(), edited.toJson());
        expect(opened.imported!.toJson(), _program('p', 'P').toJson());
        expect(opened.changes.single.patch, swap.patch);
        expect([
          for (final entry in await programs.library()) entry.program.name,
        ], contains('P edited'));
        // Never started: its first cycle is still ahead.
        expect((opened.cycle, opened.isActive), (1, false));
      },
    );

    test('a program the lifter made has no version to go back to', () async {
      await programs.create(edited);
      final opened = (await programs.forEditing('p'))!;
      expect(opened.imported, isNull);
      expect(opened.program.toJson(), edited.toJson());
    });

    test('the days with a workout in any cycle are named', () async {
      await programs.save(_program('p', 'P'));
      await programs.save(_program('q', 'Q'));
      expect((await programs.forEditing('p'))!.trainedDayIds, isEmpty);
      await workouts.saveAll([
        _workout('w1', 'p', 1, 5),
        _workout('w2', 'p', 2, 6),
      ]);
      expect((await programs.forEditing('p'))!.trainedDayIds, {'d1'});
      expect((await programs.forEditing('q'))!.trainedDayIds, isEmpty);
    });

    test('importing a program again replaces the lifter’s edit', () async {
      await programs.save(_program('p', 'P'));
      await programs.saveEdited(edited, const []);
      await programs.save(_program('p', 'P'));
      final opened = (await programs.forEditing('p'))!;
      expect(opened.program.toJson(), opened.imported!.toJson());
    });
  });
}
