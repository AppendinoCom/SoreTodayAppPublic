import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/data/gym_repository.dart';
import 'package:soretoday/data/body_weight_repository.dart';
import 'package:soretoday/data/week_plan_repository.dart';
import 'package:soretoday/domain/body_weight/body_weight.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_plan/week_plan.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';

import '../support/schema_v2.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = databaseOfSchema2(
      rows: [
        "INSERT INTO exercises VALUES ('press', 'Press', '[\"Chest\"]', "
            "'[]', '[]', NULL, NULL, '[]')",
        "INSERT INTO programs VALUES ('p', 'P', '{}')",
        "INSERT INTO program_runs VALUES ('p', 2, 1, '2026-01-05T10:00:00.000Z', NULL)",
        "INSERT INTO workouts VALUES ('w', '2026-01-05T10:00:00.000Z', NULL, 'p', 2, 1, 'd1')",
        "INSERT INTO workout_exercises VALUES ('w.1', 'w', 0, 'press', 's1')",
        "INSERT INTO logged_sets VALUES ('w.1.1', 'w.1', 'working', 0, 50, "
            "NULL, 8, 1, NULL, '2026-01-05T10:05:00.000Z', NULL)",
      ],
    );
  });
  tearDown(() => db.close());

  test('a database of schema 2 is brought to the current schema', () async {
    final version = await db
        .customSelect('PRAGMA user_version')
        .getSingle()
        .then((row) => row.read<int>('user_version'));
    expect(version, db.schemaVersion);
  });

  test('exercises gain the columns of the lifter’s own exercises', () async {
    final repository = ExerciseRepository(db);
    final press = (await repository.all())['press']!;
    expect(
      (press.isCustom, press.isArchived, press.inputMode),
      (false, false, null),
    );
    await repository.saveCustom(const Exercise(id: 'own.1', name: 'Mine'));
    expect((await repository.all())['own.1']!.isCustom, isTrue);
  });

  test('exercises say where they come from and can hold steps', () async {
    final repository = ExerciseRepository(db);
    final press = (await repository.all())['press']!;
    expect(press.source, ExerciseSource.program);
    expect(press.libraryId, isNull);
    expect(press.instructions, isEmpty);
    expect(press.primaryMuscles, ['Chest']);

    await repository.restoreAll(const [
      Exercise(
        id: 'lib.0025',
        name: 'Barbell Bench Press',
        source: ExerciseSource.library,
        libraryId: '0025',
        equipment: ['barbell'],
        instructions: ['Lie down.', 'Press.'],
      ),
    ]);
    final bench = (await repository.all())['lib.0025']!;
    expect(bench.source, ExerciseSource.library);
    expect(bench.libraryId, '0025');
    expect(bench.instructions, ['Lie down.', 'Press.']);
  });

  test(
    'an exercise of the lifter’s own from schema 5 stays their own',
    () async {
      final older = databaseOfSchema5(
        rows: [
          "INSERT INTO exercises VALUES ('own.1', 'Mine', '[]', '[]', '[]', "
              "NULL, NULL, '[]', 'time', 1, 0)",
          "INSERT INTO exercises VALUES ('press', 'Press', '[]', '[]', '[]', "
              "NULL, NULL, '[]', NULL, 0, 0)",
        ],
      );
      addTearDown(older.close);
      final sources = {
        for (final row in await older.select(older.exercises).get())
          row.id: (row.source, row.isCustom),
      };
      expect(sources, {
        'own.1': (ExerciseSource.own, true),
        'press': (ExerciseSource.program, false),
      });
      final mine = (await ExerciseRepository(older).all())['own.1']!;
      expect((mine.source, mine.isCustom), (ExerciseSource.own, true));
    },
  );

  test('a run keeps its cycle and follows what was trained last', () async {
    final run = await db.select(db.programRuns).getSingle();
    expect(
      (run.cycle, run.isActive, run.nextWeekNumber, run.nextDayId),
      (2, true, null, null),
    );
  });

  test('a program keeps the version it was imported as', () async {
    final program = await db.select(db.programs).getSingle();
    expect((program.document, program.original), ('{}', '{}'));
  });

  test('logged sets survive with what they held', () async {
    final set = await db.select(db.loggedSets).getSingle();
    expect((set.weight, set.reps, set.rir), (50, 8, 1));
    expect(set.loggedAt, DateTime.utc(2026, 1, 5, 10, 5));
  });

  test('a workout gains what the workout screen records', () async {
    final exercise = await db.select(db.workoutExercises).getSingle();
    expect((exercise.skipped, exercise.extraSets), (false, null));
    final set = await db.select(db.loggedSets).getSingle();
    expect(set.seconds, isNull);
  });

  test(
    'a workout from before routines is still a day of its program',
    () async {
      final workout = (await WorkoutRepository(db).find('w'))!;
      expect(
        (workout.plan, workout.routineId, workout.name),
        (null, null, null),
      );
      expect(workout.position?.dayId, 'd1');
      expect(workout.exercises.single.sets.single.weight, 50);
    },
  );

  test('a database of schema 8 gains routines and plans of workouts', () async {
    final older = databaseOfSchema8(
      rows: [
        "INSERT INTO workouts VALUES ('free', '2026-02-01T10:00:00.000Z', "
            'NULL, NULL, NULL, NULL, NULL)',
      ],
    );
    addTearDown(older.close);
    final routines = RoutineRepository(older);
    expect(await routines.all(), isEmpty);
    const routine = Routine(
      id: 'r1',
      name: 'Push',
      slots: [Slot(id: 's1', exerciseId: 'press')],
    );
    await routines.save(routine, at: DateTime.utc(2026, 12, 5));
    expect((await routines.all()).single.routine.name, 'Push');

    final workouts = WorkoutRepository(older);
    final free = (await workouts.find('free'))!;
    expect((free.isFree, free.plan, free.name), (true, null, null));
    await workouts.setPlan('free', routine);
    await workouts.setRoutine('free', routineId: 'r1', name: 'Push');
    final planned = (await workouts.find('free'))!;
    expect(planned.plan?.slots.single.exerciseId, 'press');
    expect((planned.routineId, planned.name), ('r1', 'Push'));
  });

  test('gyms can be kept after the upgrade', () async {
    final gyms = GymRepository(db);
    expect(await gyms.all(), isEmpty);
    await gyms.save(
      const Gym(
        id: 'home',
        name: 'Home',
        equipment: {'dumbbell', 'flat-bench'},
      ),
    );
    final home = (await gyms.all()).single;
    expect(home.equipment, {'dumbbell', 'flat-bench'});
    expect(home.note, isNull);
  });

  test('a database of schema 10 gains the week plan and weigh-ins', () async {
    final older = databaseOfSchema10(
      rows: [
        "INSERT INTO routines VALUES ('r1', 'Push', "
            "'{\"id\":\"r1\",\"name\":\"Push\"}', 0, "
            "'2026-12-01T10:00:00.000Z', '2026-12-01T10:00:00.000Z')",
        "INSERT INTO gyms VALUES ('home', 'Home', '[]', 0, NULL)",
      ],
    );
    addTearDown(older.close);
    expect((await GymRepository(older).all()).single.name, 'Home');

    final weeks = WeekPlanRepository(older);
    expect((await weeks.plan()).isEmpty, isTrue);
    expect(await weeks.moves(), isEmpty);
    await weeks.setDay(1, 'r1');
    await weeks.addMove(
      DayMove(
        from: CalendarDay(2026, 11, 30),
        to: CalendarDay(2026, 12, 1),
        movedAt: DateTime.utc(2026, 11, 30, 8),
      ),
    );
    expect((await weeks.plan()).routineByWeekday, {1: 'r1'});
    expect((await weeks.moves()).single.to, CalendarDay(2026, 12, 1));

    final weights = BodyWeightRepository(older);
    expect(await weights.all(), isEmpty);
    await weights.save(
      WeighIn(id: 'b1', day: CalendarDay(2026, 12, 5), kilograms: 81.5),
    );
    expect((await weights.latest())?.kilograms, 81.5);
  });
}
