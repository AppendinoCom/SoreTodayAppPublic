import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/routine_folder_repository.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/routine_folders/routine_shelf.dart';
import 'package:soretoday/features/history/history_log_view.dart';
import 'package:soretoday/features/program/library/library_pages.dart';
import 'package:soretoday/features/program/library/workouts_search_screen.dart';
import 'package:soretoday/features/program/templates/plan_picker_page.dart';
import 'package:soretoday/features/program/program_library_screen.dart';
import 'package:soretoday/features/program/program_screen.dart';
import 'package:soretoday/features/program/routines/routine_editor_screen.dart';
import 'package:soretoday/features/progress/progress_screen.dart';

import '../../support/app_harness.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../../support/under_bars.dart';
import '../../support/workouts_nav.dart';

/// Workouts as a library: quick starts, then the program, the routines and
/// the plans to start from, each a tap away from a page of its own.
void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  Future<void> tapKey(WidgetTester tester, String key) async {
    final finder = find.byKey(ValueKey(key));
    await revealClear(tester, finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> saveRoutines(List<String> names) async {
    final routines = RoutineRepository(db);
    for (final name in names) {
      await routines.save(
        Routine(id: 'r.$name', name: name),
        at: testNow,
      );
    }
  }

  testWidgets('the program shows its week, today\'s place and opens its '
      'page', (tester) async {
    await seedFixture(db);
    await pumpApp(tester, db);
    await openTab(tester, 'Workouts');

    expect(find.text('Program'), findsOneWidget);
    expect(find.text('All programs'), findsOneWidget);
    expect(find.text('P'), findsOneWidget);
    expect(find.text('Week 2 of 2 · 2 days a week'), findsOneWidget);
    // Week 2: day 1 is begun, day 2 waits.
    expect(find.text('Day 1: A'), findsOneWidget);
    expect(find.text('Day 2: B'), findsOneWidget);
    expect(find.text('In progress'), findsWidgets);

    await tapKey(tester, 'wk_open_program');
    expect(find.byType(ProgramPage), findsOneWidget);
    expect(find.text('Weeks'), findsOneWidget);
    // Edit and manage live on the program's page now.
    expect(find.byKey(const ValueKey('program_edit')), findsOneWidget);
    expect(find.byKey(const ValueKey('program_manage')), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tapKey(tester, 'wk_all_programs');
    expect(find.byType(ProgramLibraryScreen), findsOneWidget);
  });

  testWidgets('without a program, an invitation to browse programs', (
    tester,
  ) async {
    await pumpApp(tester, db);
    await openTab(tester, 'Workouts');

    expect(find.text('Train by a program'), findsOneWidget);
    expect(find.text('All programs'), findsNothing);
    await tapKey(tester, 'wk_browse_programs');
    expect(find.byType(PlanPickerPage), findsOneWidget);
  });

  testWidgets('programs the lifter has are in reach without one in use', (
    tester,
  ) async {
    await ProgramRepository(db).save(const Program(id: 'own', name: 'Mine'));
    await pumpApp(tester, db);
    await openTab(tester, 'Workouts');

    expect(find.byKey(const ValueKey('wk_no_program')), findsOneWidget);
    await tapKey(tester, 'wk_all_programs');
    expect(find.byType(ProgramLibraryScreen), findsOneWidget);
    expect(find.text('Mine'), findsOneWidget);
  });

  testWidgets('my routines show the first four, a folder as one, and see '
      'all', (tester) async {
    await saveRoutines(['Push', 'Pull', 'Legs', 'Hotel A', 'Hotel B', 'Arms']);
    final folders = RoutineFolderRepository(db);
    await folders.create('f.hotel', 'Hotel workouts', at: testNow);
    final shelf = await folders.shelf();
    await folders.save(
      RoutineShelf(
        folders: shelf.folders,
        routines: [
          for (final r in shelf.routines)
            FiledRoutine(
              r.routineId,
              r.routineId.startsWith('r.Hotel') ? 'f.hotel' : null,
            ),
        ],
      ),
    );
    await pumpApp(tester, db);
    await openTab(tester, 'Workouts');

    expect(find.text('My routines'), findsOneWidget);
    expect(find.text('See all 6'), findsOneWidget);
    for (final name in ['Push', 'Pull', 'Legs', 'Arms']) {
      await revealClear(tester, find.text(name));
      expect(find.text(name), findsOneWidget);
    }
    // Four rows: the folder waits behind See all.
    expect(find.text('Hotel workouts'), findsNothing);
    expect(find.text('Hotel A'), findsNothing);

    await tapKey(tester, 'wk_see_all_routines');
    expect(find.byType(RoutinesPage), findsOneWidget);
    expect(find.text('Hotel workouts'), findsOneWidget);
  });

  testWidgets('a folder in the first four stands for its routines', (
    tester,
  ) async {
    await saveRoutines(['Push', 'Hotel A', 'Hotel B']);
    final folders = RoutineFolderRepository(db);
    await folders.create('f.hotel', 'Hotel workouts', at: testNow);
    final shelf = await folders.shelf();
    await folders.save(
      RoutineShelf(
        folders: shelf.folders,
        routines: [
          for (final r in shelf.routines)
            FiledRoutine(
              r.routineId,
              r.routineId == 'r.Push' ? null : 'f.hotel',
            ),
        ],
      ),
    );
    await pumpApp(tester, db);
    await openTab(tester, 'Workouts');

    await revealClear(tester, find.text('Hotel workouts'));
    expect(find.text('Folder · 2 routines'), findsOneWidget);
    expect(find.text('Hotel A'), findsNothing);
    await tapKey(tester, 'wk_folder_f.hotel');
    expect(find.byType(RoutinesPage), findsOneWidget);
  });

  testWidgets('start from a plan leads to the ready-made ones and imports', (
    tester,
  ) async {
    await pumpApp(tester, db);
    await openTab(tester, 'Workouts');

    expect(find.text('Start from a plan'), findsOneWidget);
    await tapKey(tester, 'wk_ready_made');
    expect(find.byType(PlanPickerPage), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tapKey(tester, 'wk_import');
    expect(find.text('A plan file'), findsOneWidget);
    expect(find.text('A program or a SoreToday export'), findsOneWidget);
    expect(find.text('History from another app'), findsOneWidget);
  });

  testWidgets('the header has only search; new things are on the page', (
    tester,
  ) async {
    await saveRoutines(['Push day', 'Pull day']);
    await pumpApp(tester, db);
    await openTab(tester, 'Workouts');

    // No menu drops down from the corner any more.
    expect(find.byKey(const ValueKey('wk_add')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('wk_search')));
    await tester.pumpAndSettle();
    expect(find.byType(WorkoutsSearchScreen), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('wk_search_field')),
      'push',
    );
    await tester.pumpAndSettle();
    expect(find.text('Push day'), findsOneWidget);
    expect(find.text('Pull day'), findsNothing);
    await tester.enterText(find.byKey(const ValueKey('wk_search_field')), 'zz');
    await tester.pumpAndSettle();
    expect(find.text('Nothing matches “zz”'), findsOneWidget);
  });

  testWidgets('two routines of one name are told apart by their folder', (
    tester,
  ) async {
    await saveRoutines(['Upper #1', 'Lower #1']);
    await RoutineRepository(db).save(
      const Routine(id: 'other', name: 'Upper #1'),
      at: testNow,
    );
    final folders = RoutineFolderRepository(db);
    await folders.create('f4', 'Upper/Lower 4x', at: testNow);
    await folders.create('f6', 'Upper/Lower 6x', at: testNow);
    await folders.save(
      (await folders.shelf())
          .moveToFolder('r.Upper #1', 'f4')
          .moveToFolder('other', 'f6'),
    );
    await pumpApp(tester, db);
    await openTab(tester, 'Workouts');
    await tapKey(tester, 'wk_search');
    await tester.enterText(find.byKey(const ValueKey('wk_search_field')), '#1');
    await tester.pumpAndSettle();

    expect(find.text('Upper #1'), findsNWidgets(2));
    expect(find.text('Upper/Lower 4x'), findsOneWidget);
    expect(find.text('Upper/Lower 6x'), findsOneWidget);
  });

  testWidgets('with routines, a row under them makes a new one', (
    tester,
  ) async {
    await saveRoutines(['Push day']);
    await pumpApp(tester, db);
    await openTab(tester, 'Workouts');

    await tapKey(tester, 'wk_new_routine');
    expect(find.byType(RoutineEditorScreen), findsOneWidget);
  });

  testWidgets('a new program starts from Start from a plan', (tester) async {
    await pumpApp(tester, db);
    await openTab(tester, 'Workouts');

    await tapKey(tester, 'wk_new_program');
    expect(find.text('Create'), findsOneWidget);
  });

  group('old links to a part of Workouts', () {
    test('lead to where the part lives now', () {
      expect(workoutsPartTarget('program'), programRoute);
      expect(workoutsPartTarget('routines'), routinesRoute);
      expect(workoutsPartTarget('templates'), templatesRoute);
      expect(workoutsPartTarget('history'), historyRoute);
      expect(workoutsPartTarget('nonsense'), workoutsRoute);
      expect(workoutsPartTarget(null), workoutsRoute);
    });

    testWidgets('open those pages in the app', (tester) async {
      await seedFixture(db);
      await pumpApp(tester, db);

      await goTo(tester, workoutsPartRoute('program'));
      expect(find.byType(ProgramPage), findsOneWidget);
      await goTo(tester, workoutsPartRoute('routines'));
      expect(find.byType(RoutinesPage), findsOneWidget);
      await goTo(tester, workoutsPartRoute('templates'));
      expect(find.byType(PlanPickerPage), findsOneWidget);
      await goTo(tester, workoutsPartRoute('history'));
      expect(find.byType(ProgressScreen), findsOneWidget);
      expect(find.byType(HistoryLogView), findsOneWidget);
      await goTo(tester, workoutsPartRoute('other'));
      expect(find.byType(ProgramScreen), findsOneWidget);
    });
  });
}
