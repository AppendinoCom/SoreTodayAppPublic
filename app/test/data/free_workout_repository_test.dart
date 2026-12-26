import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/data/workout_session_repository.dart';
import 'package:soretoday/data/workout_starter.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/workout_sheet.dart';

import '../support/test_database.dart';

final _now = DateTime.utc(2026, 12, 5, 9);

const _upper = Routine(
  id: 'r1',
  name: 'Upper',
  slots: [
    Slot(id: 's1', exerciseId: 'press', sets: [PlannedSet(), PlannedSet()]),
  ],
);

LoggedSet _set(int index) =>
    LoggedSet(type: SetType.working, index: index, loggedAt: _now, reps: 8);

void main() {
  late AppDatabase db;
  late WorkoutRepository workouts;

  setUp(() {
    db = testDatabase();
    workouts = WorkoutRepository(db, newId: countingIds());
  });
  tearDown(() => db.close());

  test('a free workout carries its plan, routine and name', () async {
    final started = await workouts.start(
      plan: _upper,
      routineId: 'r1',
      name: 'Upper',
      at: _now,
    );
    final workout = (await workouts.find(started.id))!;

    expect(workout.isFree, isTrue);
    expect(workout.position, isNull);
    expect(workout.routineId, 'r1');
    expect(workout.name, 'Upper');
    expect(workout.plan!.slots.single.sets, hasLength(2));
  });

  test('an empty workout has no plan until it gets one', () async {
    final started = await workouts.start(at: _now);
    expect((await workouts.find(started.id))!.plan, isNull);

    await workouts.setPlan(started.id, _upper);
    await workouts.setRoutine(started.id, routineId: 'r9', name: 'Kept');
    final workout = (await workouts.find(started.id))!;
    expect(workout.plan!.slots.single.exerciseId, 'press');
    expect(workout.routineId, 'r9');
    expect(workout.name, 'Kept');
  });

  test('a deleted workout takes its sets along', () async {
    final started = await workouts.start(plan: _upper, at: _now);
    await workouts.logSet(
      started.id,
      exerciseId: 'press',
      slotId: 's1',
      set: _set(0),
    );
    await workouts.delete(started.id);

    expect(await workouts.find(started.id), isNull);
    expect(await db.select(db.workoutExercises).get(), isEmpty);
    expect(await db.select(db.loggedSets).get(), isEmpty);
  });

  test(
    'the open free workout is the last one begun and not finished',
    () async {
      final since = _now.subtract(const Duration(hours: 24));
      expect(await workouts.openFreeWorkout(since: since), isNull);

      // A workout of a program and an old one do not count.
      await workouts.start(
        position: const ProgramPosition(
          programId: 'p',
          cycle: 1,
          weekNumber: 1,
          dayId: 'd1',
        ),
        at: _now,
      );
      await workouts.start(at: _now.subtract(const Duration(days: 3)));
      expect(await workouts.openFreeWorkout(since: since), isNull);

      final first = await workouts.start(name: 'First', at: _now);
      final second = await workouts.start(
        name: 'Second',
        at: _now.add(const Duration(minutes: 5)),
      );
      expect((await workouts.openFreeWorkout(since: since))!.id, second.id);

      await workouts.setCompleted(second.id, _now);
      expect((await workouts.openFreeWorkout(since: since))!.id, first.id);
    },
  );

  test('an exercise added to a program workout gets sets to fill', () async {
    final session = WorkoutSessionRepository(db, newId: countingIds());
    final started = await workouts.start(
      position: const ProgramPosition(
        programId: 'p',
        cycle: 1,
        weekNumber: 1,
        dayId: 'd1',
      ),
      at: _now,
    );
    await session.addExercise(started.id, exerciseId: 'curl', setCount: 3);
    // Adding it again changes nothing.
    await session.addExercise(started.id, exerciseId: 'curl', setCount: 5);

    final workout = (await workouts.find(started.id))!;
    expect(workout.exercises.single.exerciseId, 'curl');
    expect(workout.exercises.single.slotId, isNull);
    final sheet = buildWorkoutSheets(plan: _upper, workout: workout).last;
    expect(sheet.isOutsidePlan, isTrue);
    expect(sheet.lines, hasLength(3));
    expect(sheet.lines.every((line) => line.type == SetType.working), isTrue);
  });

  group('the workout starter', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(() => _now),
        ],
      );
    });
    tearDown(() => container.dispose());

    test('opens an empty workout now', () async {
      final id = await container.read(workoutStarterProvider).start();
      final workout = (await workouts.find(id))!;

      expect(workout.isFree, isTrue);
      expect(workout.plan, isNull);
      expect(workout.name, isNull);
      expect(workout.startedAt.toUtc(), _now);
      expect(workout.completedAt, isNull);
    });

    test('copies the plan and names the workout after it', () async {
      final starter = container.read(workoutStarterProvider);
      final id = await starter.start(plan: _upper, routineId: 'r1');
      final workout = (await workouts.find(id))!;
      expect(workout.plan!.slots.single.id, 's1');
      expect(workout.routineId, 'r1');
      expect(workout.name, 'Upper');

      final named = await starter.start(plan: _upper, name: ' For today ');
      expect((await workouts.find(named))!.name, 'For today');
      expect((await workouts.find(named))!.routineId, isNull);
    });
  });
}
