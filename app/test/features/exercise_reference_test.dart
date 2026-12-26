import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/progress_reference_repository.dart';

import '../support/test_database.dart';
import '../support/training_app.dart';
import '../support/under_bars.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
  });
  tearDown(() => db.close());

  Future<void> openBenchPress(WidgetTester tester) async {
    await pumpTrainingApp(tester, db);
    await openHistory(tester);
    await tester.tap(find.text('1 h 05 min'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bench Press'));
    await tester.pumpAndSettle();
    await scrollClear(
      tester,
      find.text('Progress reference'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
  }

  Finder text(String start) => find.textContaining(start);

  testWidgets('the exercise page shows where its progress counts from and '
      'lets it be cleared', (tester) async {
    final references = ProgressReferenceRepository(db);
    // Set after the workout of Nov 30: that workout is the reference.
    await references.put('press', DateTime(2026, 11, 30, 18));
    await openBenchPress(tester);

    expect(text('Counts from the workout of'), findsOneWidget);
    expect(text('Nov 30'), findsWidgets);

    await revealClear(tester, find.text('Count all'));
    await tester.tap(find.text('Count all'));
    await tester.pumpAndSettle();

    expect(await references.of('press'), isNull);
    expect(text('All your workouts count'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a workout is picked as the new reference', (tester) async {
    final references = ProgressReferenceRepository(db);
    await openBenchPress(tester);

    await revealClear(tester, find.text('Choose workout'));
    await tester.tap(find.text('Choose workout'));
    await tester.pumpAndSettle();
    final first = find.byType(ListTile).last;
    await tester.tap(first);
    await tester.pumpAndSettle();

    // The oldest workout, Nov 23 at noon.
    expect(await references.of('press'), DateTime(2026, 11, 23, 12).toUtc());
    expect(text('Counts from the workout of'), findsOneWidget);
    await closeApp(tester);
  });
}
