import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/features/workout/exercise_card.dart';
import 'package:soretoday/features/workout/set_row.dart';
import 'package:soretoday/features/workout/workout_screen.dart';

import '../support/free_app.dart';
import '../support/test_database.dart';
import '../support/training_app.dart';

void main() {
  late AppDatabase db;
  late WorkoutRepository workouts;
  late RoutineRepository routines;

  setUp(() async {
    db = testDatabase();
    workouts = WorkoutRepository(db);
    routines = RoutineRepository(db);
    await seedTraining(db);
  });
  tearDown(() => db.close());

  Future<Workout> openWorkout() async => (await workouts.openFreeWorkout(
    since: trainingNow.subtract(const Duration(days: 1)),
  ))!;

  Finder inWorkout(String text) => find.descendant(
    of: find.byType(WorkoutScreen),
    matching: find.text(text),
  );

  testWidgets('an empty workout starts from Today and takes exercises', (
    tester,
  ) async {
    await pumpFreeApp(tester, db);

    // Without a program or a plan Today offers an empty workout.
    await tapOn(tester, find.byKey(const Key('today_start_empty')));
    expect(inWorkout('Free workout'), findsOneWidget);
    expect(find.text('Add your first exercise'), findsOneWidget);
    expect(find.text('Finish workout'), findsNothing);
    expect(find.textContaining('Week'), findsNothing);

    // New to the lifter: three working sets to fill, no effort asked.
    await tapOn(tester, find.text('Add exercise'));
    await tapOn(tester, find.text('Dip'));
    expect(find.widgetWithText(ExerciseCard, 'Dip'), findsOneWidget);
    expect(find.byType(SetRow), findsNWidgets(3));
    expect(find.text('RIR'), findsNothing);
    expect(find.text('Add your first exercise'), findsNothing);

    // Done before: as many working sets as last time.
    await tapOn(tester, find.text('Add exercise'));
    await tapOn(tester, find.text('Cable Curl'));
    expect(find.byType(SetRow), findsNWidgets(1));

    final workout = await openWorkout();
    expect(workout.isFree, isTrue);
    expect(
      [for (final slot in workout.plan!.slots) slot.exerciseId],
      ['dip', 'curl'],
    );
    expect(workout.plan!.slots.first.sets, hasLength(3));
    await closeApp(tester);
  });

  testWidgets('a finished empty workout can be kept as a routine', (
    tester,
  ) async {
    await pumpFreeApp(tester, db);
    await tapOn(tester, find.byKey(const Key('today_start_empty')));
    await tapOn(tester, find.text('Add exercise'));
    await tapOn(tester, find.text('Dip'));
    await logSetOf(tester, 'working-0', load: '20', count: '10');
    await logSetOf(tester, 'working-1', load: '20', count: '9');
    final workoutId = (await openWorkout()).id;

    await tapOn(tester, find.text('Finish workout'));
    expect(find.text('Update routine'), findsNothing);
    await tapOn(tester, find.text('Save as routine'));
    await tester.enterText(find.byType(TextField).last, 'Dip day');
    await tester.pumpAndSettle();
    await tapOn(tester, find.text('Save'));
    expect(find.text('Saved to your routines'), findsOneWidget);
    expect(find.text('Save as routine'), findsNothing);
    await tapOn(tester, find.text('Done'));

    final stored = (await routines.all()).single.routine;
    expect(stored.name, 'Dip day');
    expect(stored.slots.single.exerciseId, 'dip');
    expect(stored.slots.single.sets, hasLength(3));
    final workout = (await workouts.find(workoutId))!;
    expect(workout.completedAt, isNotNull);
    expect(workout.routineId, stored.id);
    expect(workout.name, 'Dip day');

    // Back on Today the day is done.
    expect(find.byKey(const Key('today_hero_done')), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a routine starts a workout that follows it and asks no RIR', (
    tester,
  ) async {
    await saveRoutine(db, upperRoutine);
    await pumpFreeApp(tester, db);

    expect(find.text('Upper'), findsOneWidget);
    await tapOn(tester, find.byKey(const Key('today_start_routine_r.upper')));
    expect(inWorkout('Upper'), findsOneWidget);
    expect(find.textContaining('Week'), findsNothing);
    expect(find.widgetWithText(ExerciseCard, 'Bench Press'), findsOneWidget);
    expect(find.widgetWithText(ExerciseCard, 'Back Squat'), findsOneWidget);
    expect(find.byType(SetRow), findsNWidgets(2));
    expect(find.text('RIR'), findsNothing);

    final workout = await openWorkout();
    expect(workout.routineId, 'r.upper');
    expect(workout.name, 'Upper');
    expect(workout.plan!.slots, hasLength(2));

    // Trained as planned: nothing to bring the routine up to.
    await logSetOf(tester, 'working-0', load: '80', count: '8');
    await tapOn(tester, find.text('Finish workout'));
    expect(find.text('Summary'), findsWidgets);
    expect(find.text('Update routine'), findsNothing);
    expect(find.text('Save as routine'), findsNothing);
    await closeApp(tester);
  });

  testWidgets('a workout trained differently offers to update its routine', (
    tester,
  ) async {
    await saveRoutine(db, upperRoutine);
    await pumpFreeApp(tester, db);
    await tapOn(tester, find.byKey(const Key('today_start_routine_r.upper')));

    await tapOn(tester, find.byTooltip('Add set'));
    expect(find.byType(SetRow), findsNWidgets(3));
    await logSetOf(tester, 'working-2', load: '70', count: '10');
    await tapOn(tester, find.text('Finish workout'));
    await tapOn(tester, find.text('Update routine'));
    expect(find.text('Routine updated'), findsOneWidget);

    final stored = (await routines.find('r.upper'))!;
    expect(stored.name, 'Upper');
    expect(stored.slots.first.sets, hasLength(3));
    expect(stored.slots.last.sets, hasLength(1));
    await closeApp(tester);
  });

  testWidgets('an exercise without sets leaves a free workout again', (
    tester,
  ) async {
    await saveRoutine(db, upperRoutine);
    await pumpFreeApp(tester, db);
    await tapOn(tester, find.byKey(const Key('today_start_routine_r.upper')));

    await tapOn(
      tester,
      find.descendant(
        of: find.widgetWithText(ExerciseCard, 'Bench Press'),
        matching: find.byTooltip('Exercise actions'),
      ),
    );
    await tapOn(tester, find.text('Remove from workout').last);
    expect(find.widgetWithText(ExerciseCard, 'Bench Press'), findsNothing);
    expect((await openWorkout()).plan!.slots.single.exerciseId, 'squat');
    // The routine itself is as it was.
    expect((await routines.find('r.upper'))!.slots, hasLength(2));
    await closeApp(tester);
  });

  group('with a program', () {
    setUp(() async {
      final programs = ProgramRepository(db);
      await programs.save(
        const Program(
          id: 'plain',
          name: 'Plain',
          days: [
            Routine(
              id: 'd1',
              name: 'Push',
              slots: [
                Slot(
                  id: 's1',
                  exerciseId: 'press',
                  sets: [PlannedSet(), PlannedSet()],
                ),
              ],
            ),
          ],
        ),
      );
      await programs.activate('plain', cycle: 1, at: trainingNow);
    });

    testWidgets('one without weeks shows no week anywhere', (tester) async {
      await pumpFreeApp(tester, db);

      expect(find.text('Push'), findsWidgets);
      expect(find.textContaining('Week'), findsNothing);
      await tapOn(tester, find.text('Start workout'));
      expect(inWorkout('Push'), findsOneWidget);
      expect(find.textContaining('Week'), findsNothing);
      await closeApp(tester);
    });

    testWidgets('an added exercise stands outside the plan and can go', (
      tester,
    ) async {
      await pumpFreeApp(tester, db);
      await tapOn(tester, find.text('Start workout'));

      await tapOn(tester, find.byTooltip('Workout actions'));
      await tapOn(tester, find.text('Add exercise').last);
      await tapOn(tester, find.text('Cable Curl'));
      expect(find.widgetWithText(ExerciseCard, 'Cable Curl'), findsOneWidget);
      // One working set, as last time.
      expect(find.byType(SetRow), findsNWidgets(1));

      final workoutId = (await workouts.ofRun('plain', 1)).single.id;
      final workout = (await workouts.find(workoutId))!;
      expect(workout.position!.dayId, 'd1');
      expect(workout.plan, isNull);
      final added = workout.exercises.single;
      expect(added.exerciseId, 'curl');
      expect(added.slotId, isNull);

      await tapOn(
        tester,
        find.descendant(
          of: find.widgetWithText(ExerciseCard, 'Cable Curl'),
          matching: find.byTooltip('Exercise actions'),
        ),
      );
      await tapOn(tester, find.text('Remove from workout').last);
      expect(find.widgetWithText(ExerciseCard, 'Cable Curl'), findsNothing);
      expect((await workouts.find(workoutId))!.exercises, isEmpty);
      await closeApp(tester);
    });

    testWidgets('another workout is two taps away and leaves the program be', (
      tester,
    ) async {
      await saveRoutine(db, upperRoutine);
      await pumpFreeApp(tester, db);

      await tapOn(tester, find.byKey(const Key('today_something_else')));
      expect(find.byKey(const Key('today_other_routine')), findsOneWidget);
      await tapOn(tester, find.byKey(const Key('today_other_empty')));
      expect(inWorkout('Free workout'), findsOneWidget);
      expect((await openWorkout()).position, isNull);
      expect(await workouts.ofRun('plain', 1), isEmpty);
      await closeApp(tester);
    });
  });
}
