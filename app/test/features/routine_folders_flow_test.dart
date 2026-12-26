import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/routine_folder_repository.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/features/program/program.dart';

import '../support/free_app.dart';
import '../support/test_database.dart';
import '../support/training_app.dart';
import '../support/workouts_nav.dart';

final _at = DateTime.utc(2026, 12, 8, 9);

void main() {
  late AppDatabase db;
  late RoutineFolderRepository folders;

  setUp(() async {
    db = testDatabase();
    folders = RoutineFolderRepository(db);
    await seedTraining(db);
    final routines = RoutineRepository(db);
    await routines.save(
      const Routine(id: 'r.bench', name: 'Bench day'),
      at: _at,
    );
    await routines.save(
      const Routine(id: 'r.rows', name: 'Row day'),
      at: _at,
    );
  });
  tearDown(() => db.close());

  Future<void> optionsOf(
    WidgetTester tester,
    String name,
    String action,
  ) async {
    await tapOn(
      tester,
      find.descendant(
        of: find.widgetWithText(RoutineCard, name),
        matching: find.byTooltip('Routine options'),
      ),
    );
    await tapOn(tester, find.text(action).last);
  }

  testWidgets('routines are filed in a folder, collapsed with it, and '
      'kept when the folder goes', (tester) async {
    await pumpFreeApp(tester, db);
    await openRoutinesPage(tester);

    await tapOn(tester, find.text('New folder'));
    await tester.enterText(find.byKey(const ValueKey('folder.name')), 'Push');
    await tapOn(tester, find.text('Save'));
    expect(find.text('Push'), findsOneWidget);
    expect(find.text('Empty'), findsOneWidget);
    expect(find.text('NOT IN A FOLDER'), findsOneWidget);

    await optionsOf(tester, 'Bench day', 'Move to folder');
    await tapOn(tester, find.text('Push').last);
    expect(
      (await folders.shelf()).routinesIn((await folders.folders()).single.id),
      ['r.bench'],
    );
    expect(find.text('1 routine'), findsOneWidget);

    // Collapsing hides its routines, the others stay.
    await tapOn(tester, find.text('Push'));
    expect(find.widgetWithText(RoutineCard, 'Bench day'), findsNothing);
    expect(find.widgetWithText(RoutineCard, 'Row day'), findsOneWidget);
    await tapOn(tester, find.text('Push'));
    expect(find.widgetWithText(RoutineCard, 'Bench day'), findsOneWidget);

    await tapOn(tester, find.byTooltip('Folder options'));
    await tapOn(tester, find.text('Rename'));
    await tester.enterText(find.byKey(const ValueKey('folder.name')), 'Push A');
    await tapOn(tester, find.text('Save'));
    expect(find.text('Push A'), findsOneWidget);

    await tapOn(tester, find.byTooltip('Folder options'));
    await tapOn(tester, find.text('Delete folder'));
    expect(find.text('Delete Push A?'), findsOneWidget);
    await tapOn(tester, find.text('Delete folder').last);
    expect(await folders.folders(), isEmpty);
    expect(find.widgetWithText(RoutineCard, 'Bench day'), findsOneWidget);
    expect(find.text('NOT IN A FOLDER'), findsNothing);
    await closeApp(tester);
  });
}
