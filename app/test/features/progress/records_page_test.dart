import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/features/exercises/exercise_detail_screen.dart';

import '../../support/fitbod_app.dart' show pushRoute;
import '../../support/insight_history.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedInsightHistory(db);
  });
  tearDown(() => db.close());

  Finder card(String id) => find.byKey(Key('record_lift_$id'));

  testWidgets('the best lifts per exercise, newest first, with the day', (
    tester,
  ) async {
    await pumpTrainingApp(tester, db);
    await pushRoute(tester, recordsRoute);

    expect(find.byKey(const Key('progress_records')), findsOneWidget);
    expect(find.text('Lifts'), findsOneWidget);
    final press = card('press');
    expect(press, findsOneWidget);
    expect(
      find.descendant(of: press, matching: find.text('Bench Press')),
      findsOneWidget,
    );
    for (final label in ['Heaviest', 'Est. 1RM', 'Most reps']) {
      expect(
        find.descendant(of: press, matching: find.text(label)),
        findsOneWidget,
        reason: label,
      );
    }
    // The heaviest bench: 80 kg × 8, first set on the first Monday.
    expect(
      find.descendant(
        of: press,
        matching: find.textContaining('80 kg × 8', findRichText: true),
      ),
      findsOneWidget,
    );
    // The bench's newest record (10 reps of a Friday drop set) is newer
    // than any of the row's.
    double top(String id) => tester.getTopLeft(card(id)).dy;
    expect(top('press'), lessThan(top('row')));
    await closeApp(tester);
  });

  testWidgets('search keeps the exercises that match; a card opens the '
      'exercise', (tester) async {
    await pumpTrainingApp(tester, db);
    await pushRoute(tester, recordsRoute);

    await tester.enterText(find.byKey(const Key('records_search')), 'squat');
    await tester.pumpAndSettle();
    expect(card('squat'), findsOneWidget);
    expect(card('press'), findsNothing);

    await tester.enterText(find.byKey(const Key('records_search')), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No records match “zzz”.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('records_search')), 'squat');
    await tester.pumpAndSettle();
    await tester.tap(card('squat'));
    await tester.pumpAndSettle();
    expect(find.byType(ExerciseDetailScreen), findsOneWidget);
    await closeApp(tester);
  });
}
