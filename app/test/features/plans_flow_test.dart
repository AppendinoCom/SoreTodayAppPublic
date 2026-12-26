import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_library_service.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/library/exercise_library.dart';
import 'package:soretoday/domain/library/exercise_matching.dart';
import 'package:soretoday/domain/workout_sheet/effort.dart';
import 'package:soretoday/features/program/program.dart';

import '../support/free_app.dart';
import '../support/plan_picker.dart';
import '../support/test_database.dart';
import '../support/training_app.dart';
import '../support/workouts_nav.dart';

void main() {
  late AppDatabase db;
  late RoutineRepository routines;

  setUp(() async {
    db = testDatabase();
    routines = RoutineRepository(db);
    await seedTraining(db);
  });
  tearDown(() => db.close());

  /// Brings the bundled exercise library in, as the start of the app does.
  Future<void> bringLibrary() => ExerciseLibraryService(
    db,
    ExerciseRepository(db),
    SettingsRepository(db),
    () async => LibraryMatcher(
      decodeExerciseLibrary(
        File('assets/library/exercises.json').readAsStringSync(),
      ),
    ),
  ).sync();

  Future<List<String>> names() async => [
    for (final entry in await routines.all()) entry.routine.name,
  ];

  Future<void> chooseOf(WidgetTester tester, String name, String action) async {
    await tapOn(
      tester,
      find.descendant(
        of: find.widgetWithText(RoutineCard, name),
        matching: find.byTooltip('Routine options'),
      ),
    );
    await tapOn(tester, find.text(action).last);
  }

  testWidgets('a routine is built, copied and deleted from Workouts', (
    tester,
  ) async {
    await pumpFreeApp(tester, db);
    await openTab(tester, 'Workouts');

    // No routine yet: the section says so and offers the first.
    expect(find.text('No routines yet'), findsOneWidget);
    await tapOn(tester, find.text('New routine'));
    expect(find.text('Add the exercises this routine is made of.'), findsOne);

    // It needs a name before it is stored.
    await tapOn(tester, find.text('Save'));
    expect(find.text('Give it a name.'), findsOneWidget);
    expect(await names(), isEmpty);

    await tester.enterText(find.byType(TextField).first, 'Legs');
    await tester.pumpAndSettle();
    await tapOn(tester, find.text('Add exercise'));
    await tapOn(tester, find.text('Back Squat'));
    await tapOn(tester, find.text('Save'));

    // Back on Workouts it leads My routines; all of them are a tap away.
    expect(find.text('Legs'), findsOneWidget);
    await tapOn(tester, find.byKey(const ValueKey('wk_see_all_routines')));
    expect(find.widgetWithText(RoutineCard, 'Legs'), findsOneWidget);
    final legs = (await routines.all()).single.routine;
    expect(legs.slots.single.exerciseId, 'squat');
    expect(tracksRir(legs.slots.single.sets), isFalse);

    // The copy keeps all of it, the note and where it came from too.
    await routines.save(
      legs.copyWith(origin: 'folder').withNote('Belt on the last set.'),
      at: trainingNow,
    );
    await tester.pumpAndSettle();
    await chooseOf(tester, 'Legs', 'Duplicate');
    expect(await names(), ['Legs', 'Legs (copy)']);
    final copy = (await routines.all()).last.routine;
    expect((copy.note, copy.origin), ('Belt on the last set.', 'folder'));
    expect(copy.slots.single.id, isNot(legs.slots.single.id));
    expect(find.widgetWithText(RoutineCard, 'Legs (copy)'), findsOneWidget);

    await chooseOf(tester, 'Legs (copy)', 'Delete');
    expect(find.text('Delete Legs (copy)?'), findsOneWidget);
    await tapOn(tester, find.text('Delete').last);
    expect(await names(), ['Legs']);
    expect(find.widgetWithText(RoutineCard, 'Legs (copy)'), findsNothing);
    await closeApp(tester);
  });

  testWidgets('a routine is edited in the editor of a day', (tester) async {
    await saveRoutine(db, upperRoutine);
    await pumpFreeApp(tester, db);
    await openRoutinesPage(tester);

    await chooseOf(tester, 'Upper', 'Edit');
    expect(find.text('Edit routine'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Upper body');
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('routine_note_field')),
        matching: find.byType(TextField),
      ),
      'Elbows tucked',
    );
    await tester.pumpAndSettle();
    await tapOn(tester, find.text('Save'));

    expect(await names(), ['Upper body']);
    expect((await routines.find('r.upper'))!.slots, hasLength(2));
    expect((await routines.find('r.upper'))!.note, 'Elbows tucked');
    expect(find.widgetWithText(RoutineCard, 'Upper body'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a routine template becomes a routine of the lifter', (
    tester,
  ) async {
    await bringLibrary();
    await pumpFreeApp(tester, db);
    await openPlanPickerByTap(tester);
    await openPlan(tester, 'Full Body A');
    await tapOn(tester, find.text('Add to my routines'));
    expect(find.text('Full Body A added to your routines'), findsOneWidget);
    // It shows among the routines, with exercises of the library.
    expect(find.widgetWithText(RoutineCard, 'Full Body A'), findsOneWidget);
    final routine = (await routines.all()).single.routine;
    expect(routine.slots, hasLength(6));
    expect(routine.slots.every((slot) => !tracksRir(slot.sets)), isTrue);
    expect(find.textContaining('Unknown exercise'), findsNothing);
    await closeApp(tester);
  });

  testWidgets('a program template starts as the program to follow', (
    tester,
  ) async {
    await bringLibrary();
    await pumpFreeApp(tester, db);
    await openPlanPickerByTap(tester);
    await openPlan(tester, 'Full Body · 3 days');
    await tapOn(tester, find.text('Add to my programs'));
    expect(find.text('Full Body · 3 days is now your program'), findsOneWidget);

    final program = (await ProgramRepository(db).activeRun())!.program;
    expect(program.id, startsWith('own.'));
    expect(program.days, hasLength(3));
    expect(program.weeks, isEmpty);
    // The plan of a program without weeks shows no week.
    expect(find.text('Full Body A'), findsWidgets);
    expect(find.textContaining('Week'), findsNothing);
    await closeApp(tester);
  });
}
