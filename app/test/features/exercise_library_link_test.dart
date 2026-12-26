import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/domain/library/library_link.dart';
import 'package:soretoday/features/exercises/exercise_picker_screen.dart';

import '../support/fitbod_app.dart';
import '../support/test_database.dart';
import '../support/training_app.dart';
import '../support/under_bars.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
    await seedGymLibrary(db);
  });
  tearDown(() => db.close());

  Future<void> tapKey(WidgetTester tester, String key) async {
    final target = find.byKey(Key(key));
    await revealClear(tester, target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('an exercise the names did not pair is linked to the library '
      'by hand, and unlinked again', (tester) async {
    final exercises = ExerciseRepository(db);
    expect((await exercises.all())['squat']!.libraryId, isNull);
    await pumpFitbodApp(tester, db);
    await pushRoute(tester, exerciseRoute('squat'));

    expect(find.text('Link to library exercise'), findsOneWidget);
    await tapKey(tester, 'exercise_link_library');
    expect(find.byType(ExercisePickerScreen), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('exercise_picker_search')),
      'full squat',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Barbell Full Squat'));
    await tester.pumpAndSettle();

    expect(find.byType(ExercisePickerScreen), findsNothing);
    final twin = find.byKey(const Key('exercise_library_twin'));
    expect(twin, findsOneWidget);
    expect(
      find.descendant(of: twin, matching: find.text('Barbell Full Squat')),
      findsOneWidget,
    );
    expect(find.text('Back Squat'), findsWidgets);
    expect(find.text('Barbell'), findsOneWidget);
    var squat = (await exercises.all())['squat']!;
    expect(squat.libraryId, '0043');
    expect(squat.name, 'Back Squat');
    expect(squat.primaryMuscles, ['Quads']);
    expect(squat.equipment, ['barbell']);
    expect(squat.instructions, ['Do it.']);

    await tapKey(tester, 'exercise_unlink_library');
    expect(find.byKey(const Key('exercise_library_twin')), findsNothing);
    // The page lost its animation header and the twin, so scroll back.
    await revealClear(
      tester,
      find.text('Link to library exercise', skipOffstage: false),
    );
    await tester.pumpAndSettle();
    expect(find.text('Link to library exercise'), findsOneWidget);
    squat = (await exercises.all())['squat']!;
    expect(squat.libraryId, unlinkedLibraryId);
    expect(squat.instructions, isEmpty);
    expect(squat.primaryMuscles, ['Quads']);
    await closeApp(tester);
  });

  testWidgets('an exercise outside the library is no twin to link to', (
    tester,
  ) async {
    await pumpFitbodApp(tester, db);
    await pushRoute(tester, exerciseRoute('squat'));
    await tapKey(tester, 'exercise_link_library');
    await tester.enterText(
      find.byKey(const Key('exercise_picker_search')),
      'cable curl',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cable Curl'));
    await tester.pumpAndSettle();

    expect(find.text('Pick an exercise from the library'), findsOneWidget);
    expect(find.byKey(const Key('exercise_library_twin')), findsNothing);
    await closeApp(tester);
  });
}
