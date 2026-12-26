import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/profile/training_profile.dart';
import 'package:soretoday/features/progress/overview/mini_charts.dart';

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

  double top(WidgetTester tester, String key) =>
      tester.getTopLeft(find.byKey(Key(key))).dy;

  Future<void> pickGoal(WidgetTester tester, String label) async {
    await tester.tap(find.byKey(const Key('progress_goal_pill')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  Future<void> openGroup(WidgetTester tester, String group) async {
    final card = find.byKey(Key('progress_group_$group'));
    await tester.scrollUntilVisible(
      card,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(card);
    await tester.pumpAndSettle();
  }

  String headline(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('progress_headline'))).data!;

  testWidgets('the overview answers for the goal and orders the groups by '
      'it; the goal pill stores the pick', (tester) async {
    await pumpTrainingApp(tester, db);
    await openTab(tester, 'Progress');

    expect(find.text('Pick a goal'), findsOneWidget);
    expect(find.byKey(const Key('progress_summary')), findsOneWidget);
    expect(
      top(tester, 'progress_group_strength'),
      lessThan(top(tester, 'progress_group_body')),
    );

    await pickGoal(tester, 'Build muscle');
    expect(find.text('Build muscle'), findsOneWidget);
    final stored = await SettingsRepository(db).all();
    expect(
      TrainingProfile.fromJson(stored[TrainingProfile.settingsKey]).goal,
      TrainingGoal.buildMuscle,
    );
    // The same sets and weights every week: nothing grows, nothing
    // drops, and the headline does not claim growth.
    expect(headline(tester), 'Holding steady');
    // The week in progress stays off the Strength sparkline: half a week
    // of sets would draw a drop under a headline about growth.
    final spark = tester.widget<Sparkline>(
      find.descendant(
        of: find.byKey(const Key('progress_group_strength')),
        matching: find.byType(Sparkline),
      ),
    );
    expect(spark.values, hasLength(7));

    await pickGoal(tester, 'Lose fat');
    // No weigh-ins: the weight cannot be judged yet.
    expect(headline(tester), 'Not enough data yet');
    expect(
      top(tester, 'progress_group_body'),
      lessThan(top(tester, 'progress_group_strength')),
    );
    await closeApp(tester);
  });

  testWidgets('Strength opens its cards over the picked range, and a muscle '
      'opens its lifts', (tester) async {
    await pumpTrainingApp(tester, db);
    await openTab(tester, 'Progress');
    await pickGoal(tester, 'Get stronger');
    await openGroup(tester, 'strength');

    expect(find.byKey(const Key('progress_page_strength')), findsOneWidget);
    expect(find.byKey(const Key('muscle_progress_card')), findsOneWidget);
    expect(find.text('Last 4 weeks against the 4 before'), findsWidgets);
    await tester.tap(find.text('3 months'));
    await tester.pumpAndSettle();
    expect(find.text('3 months against the 3 months before'), findsWidgets);

    await tester.tap(find.byKey(const Key('muscle_progress_${Muscle.chest}')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('muscle_progress_sheet_${Muscle.chest}')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('lift_row_press')), findsWidgets);
    await closeApp(tester);
  });

  testWidgets('Body gathers the weight cards; More links the rest', (
    tester,
  ) async {
    await pumpTrainingApp(tester, db);
    await openTab(tester, 'Progress');
    await openGroup(tester, 'body');
    for (final key in [
      'weight_trend_card',
      'body_fat_card',
      'body_weight_card',
    ]) {
      expect(find.byKey(Key(key)), findsOneWidget, reason: key);
    }
    await tester.pageBack();
    await tester.pumpAndSettle();

    final records = find.byKey(const Key('progress_more_records'));
    await tester.scrollUntilVisible(
      records,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('progress_more_recovery')), findsOneWidget);
    expect(find.byKey(const Key('progress_more_exercises')), findsOneWidget);
    await tester.tap(records);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('progress_records')), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('History shows the workouts and switches to a calendar', (
    tester,
  ) async {
    await pumpTrainingApp(tester, db);
    await openTab(tester, 'Progress');
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('progress_summary')), findsNothing);
    expect(
      find.byKey(const ValueKey('history_calendar_toggle')),
      findsOneWidget,
    );
    await tester.tap(find.text('Overview'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('progress_summary')), findsOneWidget);
    await closeApp(tester);
  });
}
