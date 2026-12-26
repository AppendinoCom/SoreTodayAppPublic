import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/features/exercises/exercise_picker_screen.dart';
import 'package:soretoday/features/workout/exercise_card.dart';
import 'package:soretoday/features/workout/rest/rest_signals.dart';
import 'package:soretoday/features/workout/workout_screen.dart';

import '../../support/fitbod_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import 'workout_harness.dart';
import '../../support/under_bars.dart';

/// What the gym's catalogue has on top of the program's exercises.
const _library = [
  Exercise(
    id: 'press',
    name: 'Bench press',
    primaryMuscles: ['Chest'],
    equipment: ['barbell', 'bench'],
    substitutionIds: ['dip', 'fly'],
  ),
  Exercise(id: 'fly', name: 'Cable fly', equipment: ['cable']),
  Exercise(
    id: 'db-press',
    name: 'Dumbbell Bench Press',
    primaryMuscles: ['Chest'],
    equipment: ['dumbbell', 'bench'],
  ),
  Exercise(
    id: 'push-up',
    name: 'Push-Up',
    primaryMuscles: ['Chest'],
    equipment: ['bodyweight'],
  ),
  Exercise(
    id: 'machine',
    name: 'Machine Chest Press',
    primaryMuscles: ['Chest'],
    equipment: ['machine'],
  ),
  Exercise(
    id: 'floor',
    name: 'Dumbbell Floor Press',
    primaryMuscles: ['Chest'],
    equipment: ['dumbbell'],
    isArchived: true,
  ),
  Exercise(
    id: 'pullover',
    name: 'Dumbbell Pullover',
    primaryMuscles: ['Lats'],
    equipment: ['dumbbell'],
  ),
];

void main() {
  late AppDatabase db;
  late String workoutId;

  setUp(() async {
    db = testDatabase();
    final exercises = ExerciseRepository(db);
    await exercises.saveAll(testProgram.exercises);
    // Saved as a backup would, so that the deleted one stays deleted.
    await exercises.restoreAll(_library);
    final programs = ProgramRepository(db);
    await programs.save(testProgram);
    await programs.activate('p', cycle: 1, at: WorkoutHarness.start);
    await SettingsRepository(db).put(AppPrefs.keyTimerEnabled, false);
    final workout = await WorkoutRepository(db).start(
      position: const ProgramPosition(
        programId: 'p',
        cycle: 1,
        weekNumber: 1,
        dayId: 'd1',
      ),
      at: WorkoutHarness.start,
    );
    workoutId = workout.id;
  });
  tearDown(() => db.close());

  Future<void> openAlternatives(WidgetTester tester) async {
    await pumpFitbodApp(
      tester,
      db,
      overrides: [restSignalsProvider.overrideWithValue(FakeRestSignals())],
    );
    await pushRoute(tester, workoutRoute(workoutId));
    expect(find.byType(WorkoutScreen), findsOneWidget);
    // The alternatives are behind the open card's menu.
    await tester.tap(find.byTooltip('Exercise actions').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Swap').last);
    await tester.pumpAndSettle();
  }

  Finder choice(String id) => find.byKey(Key('alternative_$id'));

  testWidgets('what the gym lacks is said, and what it allows is offered', (
    tester,
  ) async {
    await seedGyms(db, [homeGym], active: homeGym);
    await openAlternatives(tester);

    expect(
      find.descendant(
        of: find.byKey(const Key('alternatives_missing')),
        matching: find.text('Home has no Barbell, Bench press station.'),
      ),
      findsOneWidget,
    );
    // The plan's alternatives stay, with a word on the one that needs a
    // cable crossover.
    expect(choice('dip'), findsOneWidget);
    expect(
      find.descendant(
        of: choice('fly'),
        matching: find.text('Home has no Cable crossover.'),
      ),
      findsOneWidget,
    );
    // Then the chest exercises the gym has the equipment for: no
    // machine, nothing deleted, nothing for another muscle.
    expect(find.text('Possible at Home'), findsOneWidget);
    expect(choice('db-press'), findsOneWidget);
    expect(choice('push-up'), findsOneWidget);
    expect(choice('machine'), findsNothing);
    expect(choice('floor'), findsNothing);
    expect(choice('pullover'), findsNothing);
    // The other press comes before the push-up: the same movement on
    // the same bench.
    expect(
      tester.getTopLeft(choice('db-press')).dy,
      lessThan(tester.getTopLeft(choice('push-up')).dy),
    );

    await tester.tap(choice('db-press'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Swap'));
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(ExerciseCard, 'Dumbbell Bench Press'),
      findsOneWidget,
    );
    expect(find.text('ALT'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('any exercise of the library can take the place', (tester) async {
    await seedGyms(db, [homeGym], active: homeGym);
    await openAlternatives(tester);

    await revealClear(tester, find.byKey(const Key('alternatives_library')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('alternatives_library')));
    await tester.pumpAndSettle();
    expect(find.byType(ExercisePickerScreen), findsOneWidget);
    // Deleted exercises are not in the library either.
    expect(find.text('Dumbbell Floor Press'), findsNothing);
    await tester.tap(find.text('Dumbbell Pullover'));
    await tester.pumpAndSettle();

    // Back in the sheet the exercise is one more choice, already picked.
    expect(find.byType(ExercisePickerScreen), findsNothing);
    expect(choice('pullover'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Swap'));
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(ExerciseCard, 'Dumbbell Pullover'),
      findsOneWidget,
    );
    await closeApp(tester);
  });

  testWidgets('without a gym the same muscle is suggested, nothing warned', (
    tester,
  ) async {
    await openAlternatives(tester);

    expect(find.byKey(const Key('alternatives_missing')), findsNothing);
    expect(find.text('Same muscle'), findsOneWidget);
    expect(choice('machine'), findsOneWidget);
    expect(choice('floor'), findsNothing);
    expect(find.textContaining('has no'), findsNothing);
    await closeApp(tester);
  });
}
