import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/features/exercises/exercise_list_widgets.dart';

import '../support/fitbod_app.dart' show pushRoute;
import '../support/insight_history.dart';
import '../support/pinned_bar.dart';
import '../support/test_database.dart';
import '../support/training_app.dart';

/// The filter bars above lists stay at the top while the list scrolls.
void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
    await seedInsightHistory(db);
  });
  tearDown(() => db.close());

  Finder scrollOf(String key) => find
      .descendant(of: find.byKey(Key(key)), matching: find.byType(Scrollable))
      .first;

  testWidgets('Exercises tab: search and Filter stay under the slim bar', (
    tester,
  ) async {
    await pumpTrainingApp(tester, db);
    await openExercises(tester);
    final filter = find.byKey(const Key('exercise_filter_button'));
    final page = find.byType(ExerciseListRow).first;
    await expectPinnedAfterScroll(tester, filter, page: page);
    expect(find.text('Exercises').hitTestable(), findsOneWidget);

    // Typing keeps the bar where it is.
    final pinned = tester.getTopLeft(filter).dy;
    await tester.enterText(find.byType(ExerciseSearchField), 'bench');
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(filter).dy, pinned);

    await tester.tap(filter);
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('exercise picker: the bar stays under the app bar', (
    tester,
  ) async {
    await pumpTrainingApp(tester, db);
    await pushRoute(tester, exercisePickerRoute);
    final search = find.byKey(const Key('exercise_picker_search'));
    final page = find.text('Bench Press').first;
    await expectPinnedAfterScroll(tester, search, page: page);
    await closeApp(tester);
  });

  testWidgets('Records: the search stays at the top', (tester) async {
    await pumpTrainingApp(tester, db);
    await pushRoute(tester, recordsRoute);
    final search = find.byKey(const Key('records_search'));
    await expectPinnedAfterScroll(
      tester,
      search,
      page: scrollOf('progress_records'),
    );
    await tester.enterText(search, 'squat');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('record_lift_squat')), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('Strength: the range stays at the top', (tester) async {
    await pumpTrainingApp(tester, db);
    await pushRoute(tester, '$progressRoute/strength');
    await expectPinnedAfterScroll(
      tester,
      find.byKey(const Key('progress_range')),
      page: scrollOf('progress_page_strength'),
    );
    await closeApp(tester);
  });

  testWidgets('Muscle volume: the range stays at the top', (tester) async {
    await pumpTrainingApp(tester, db);
    await pushRoute(tester, muscleVolumeRoute);
    await expectPinnedAfterScroll(
      tester,
      find.byKey(const Key('volume_range_thisWeek')),
      page: scrollOf('volume_page'),
    );
    await closeApp(tester);
  });
}
