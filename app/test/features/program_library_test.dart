import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/program_repository.dart';

import '../support/app_harness.dart';
import '../support/legacy_export_fixture.dart';
import '../support/test_database.dart';
import '../support/workouts_nav.dart';

/// The fixture's program on its own, as another program.
final _programFile = jsonEncode({
  ...legacyExportFixture['program']! as Map<String, Object?>,
  'program_name': 'Q',
  'program_id': 'q',
});

void main() {
  late AppDatabase db;
  late ProgramRepository programs;

  setUp(() {
    db = testDatabase();
    programs = ProgramRepository(db);
  });
  tearDown(() => db.close());

  Future<void> openLibrary(WidgetTester tester) async {
    await openProgramPage(tester);
    await tester.tap(find.byIcon(Icons.folder_copy_outlined));
    await tester.pumpAndSettle();
  }

  Future<List<String>> stored() async => [
    for (final entry in await programs.library())
      '${entry.program.name}${entry.isActive ? '*' : ''}',
  ];

  testWidgets('a program file is added without leaving the program in use', (
    tester,
  ) async {
    await seedFixture(db);
    await pumpApp(tester, db, file: () => _programFile);
    await openLibrary(tester);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('4 workouts'), findsOneWidget);

    await tester.tap(find.text('Import from file'));
    await tester.pumpAndSettle();
    expect(find.text('Q added to your programs'), findsOneWidget);
    expect(await stored(), ['P*', 'Q']);
    expect(find.text('2 training days'), findsNWidgets(2));
  });

  testWidgets('a file that is no program is turned down', (tester) async {
    await seedFixture(db);
    await pumpApp(tester, db, file: () => '{"hello": 1}');
    await openLibrary(tester);
    await tester.tap(find.text('Import from file'));
    await tester.pumpAndSettle();
    expect(
      find.text('This file is neither a program nor a SoreToday export.'),
      findsOneWidget,
    );
    expect(await stored(), ['P*']);
  });

  testWidgets('switching keeps the other program and its cycle', (
    tester,
  ) async {
    await seedFixture(db);
    await pumpApp(tester, db, file: () => _programFile);
    await openLibrary(tester);
    await tester.tap(find.text('Import from file'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Q'));
    await tester.pumpAndSettle();
    expect(find.text('Switch to Q?'), findsOneWidget);
    await tester.tap(find.text('Switch'));
    await tester.pumpAndSettle();

    // Back on the Program tab, now with Q from its first week.
    expect(await stored(), ['Q*', 'P']);
    expect(find.text('Weeks'), findsOneWidget);
    expect(find.text('Cycle 1'), findsOneWidget);

    // P kept cycle 2 for the way back.
    await tester.tap(find.byIcon(Icons.folder_copy_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Cycle 2'), findsOneWidget);
  });

  testWidgets('a program not in use is deleted and its workouts stay', (
    tester,
  ) async {
    await seedFixture(db);
    await programs.switchTo('p', at: testNow);
    await pumpApp(tester, db, file: () => _programFile);
    await openLibrary(tester);
    await tester.tap(find.text('Import from file'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Q'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Switch'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.folder_copy_outlined));
    await tester.pumpAndSettle();

    // Every program has a menu; P, not in use any more, is listed last.
    await tester.tap(find.byTooltip('Program options').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete program'));
    await tester.pumpAndSettle();
    expect(find.text('Delete P?'), findsOneWidget);
    expect(find.textContaining('The 4 workouts'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(await stored(), ['Q*']);
    expect(await db.select(db.workouts).get(), hasLength(4));
    expect(find.text('P'), findsNothing);
  });

  testWidgets('without a program the tab offers an import', (tester) async {
    await pumpApp(tester, db, file: () => _programFile);
    await openProgramPage(tester);
    expect(find.text('No program yet'), findsOneWidget);

    await tester.tap(find.text('Import from file'));
    await tester.pumpAndSettle();
    // The first program becomes the one in use.
    expect(await stored(), ['Q*']);
    expect(find.text('Weeks'), findsOneWidget);
  });
}
