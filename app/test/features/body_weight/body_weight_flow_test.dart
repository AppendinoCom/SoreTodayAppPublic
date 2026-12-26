import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/body_weight_repository.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/body_weight/body_weight.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/features/body_weight/day_value_chart.dart';

import 'body_harness.dart';
import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../week_plan/week_harness.dart';

/// The texts the flow looks for.
const _texts = (
  title: 'Body',
  logFirst: 'Log your body weight',
  log: 'Log weight',
  save: 'Save',
  today: 'Today',
  chartLater: 'The chart shows up after the second weigh-in.',
  goalNone: 'No goal set',
  delete: 'Delete weigh-in',
  undo: 'Undo',
);

void main() {
  late AppDatabase db;
  late BodyWeightRepository weights;

  setUp(() async {
    db = testDatabase();
    weights = BodyWeightRepository(db);
    await seedTraining(db);
  });
  tearDown(() => db.close());

  testWidgets('a weigh-in is logged from Progress, edited and deleted ', (
    tester,
  ) async {
    await pumpWeekApp(tester, db);

    // Before the first weigh-in Progress invites one.
    await showProgress(tester);
    await tapOn(tester, find.text(_texts.logFirst));
    expect(find.text(_texts.title), findsOneWidget);
    expect(find.text(_texts.goalNone), findsOneWidget);

    await tapOn(tester, find.byKey(const Key('body_log')));
    await tester.enterText(find.byKey(const Key('weigh_in_weight')), '82,4');
    await tapOn(tester, find.byKey(const Key('weigh_in_save')));
    expect((await weights.latest())?.kilograms, 82.4);
    expect(find.text(_texts.chartLater), findsOneWidget);
    expect(find.byType(DayValueChart), findsNothing);

    // Changing the weigh-in keeps its day.
    await tapOn(
      tester,
      find.byKey(ValueKey('weigh_in_${CalendarDay.of(trainingNow)}')),
    );
    await tester.enterText(find.byKey(const Key('weigh_in_weight')), '82');
    await tapOn(tester, find.text(_texts.save));
    final only = (await weights.all()).single;
    expect((only.day, only.kilograms), (CalendarDay.of(trainingNow), 82.0));

    // Deleted, then brought back.
    await tapOn(
      tester,
      find.byKey(ValueKey('weigh_in_${CalendarDay.of(trainingNow)}')),
    );
    await tapOn(tester, find.text(_texts.delete));
    expect(await weights.all(), isEmpty);
    await tapOn(tester, find.text(_texts.undo));
    expect((await weights.all()).single.kilograms, 82.0);
    await closeApp(tester);
  });

  testWidgets('a goal colours the changes and draws its line', (tester) async {
    await weights.save(
      WeighIn(id: 'a', day: CalendarDay(2026, 11, 28), kilograms: 82),
    );
    await weights.save(
      WeighIn(id: 'b', day: CalendarDay(2026, 12, 1), kilograms: 81.5),
    );
    await weights.save(
      WeighIn(id: 'c', day: CalendarDay(2026, 12, 4), kilograms: 81.8),
    );
    await pumpWeekApp(tester, db);

    // Progress shows the last weigh-in and how it moved.
    await showProgress(tester);
    final card = find.byKey(const Key('body_weight_card'));
    await reveal(tester, card);
    expect(
      find.descendant(of: card, matching: find.text('81.8 kg')),
      findsOneWidget,
    );
    await tapOn(tester, card);
    expect(find.byType(DayValueChart), findsOneWidget);

    await tapOn(tester, find.byKey(const Key('body_goal')));
    await tester.enterText(find.byKey(const Key('body_goal_field')), '78');
    await tapOn(tester, find.byKey(const Key('body_goal_save')));
    final prefs = AppPrefs.fromMap(await SettingsRepository(db).all());
    expect(prefs.bodyWeightGoal, 78);
    expect(find.text('Goal 78.0 kg · 3.8 kg to go'), findsOneWidget);

    Color colourOf(String text) =>
        tester.widget<Text>(find.text(text)).style!.color!;
    final toward = colourOf('−0.5 kg'), away = colourOf('+0.3 kg');
    expect(toward, isNot(away));
    await closeApp(tester);
  });

  testWidgets('weights show in pounds for a lifter who uses them', (
    tester,
  ) async {
    await SettingsRepository(db).put(AppPrefs.keyWeightUnit, 'lb');
    await pumpWeekApp(tester, db);
    await showProgress(tester);
    await tapOn(tester, find.byKey(const Key('body_weight_card')));
    await tapOn(tester, find.byKey(const Key('body_log')));
    await tester.enterText(find.byKey(const Key('weigh_in_weight')), '180');
    await tapOn(tester, find.byKey(const Key('weigh_in_save')));
    expect((await weights.latest())!.kilograms, closeTo(81.65, 0.01));
    expect(find.text('180.0 lb'), findsWidgets);
    await closeApp(tester);
  });

  testWidgets('the chart range keeps the weigh-ins of its months', (
    tester,
  ) async {
    // trainingNow is in December 2026: one weigh-in a year ago, two in
    // the last three months.
    await weights.save(
      WeighIn(id: 'a', day: CalendarDay(2025, 11, 2), kilograms: 90),
    );
    await weights.save(
      WeighIn(id: 'b', day: CalendarDay(2026, 10, 20), kilograms: 84),
    );
    await weights.save(
      WeighIn(id: 'c', day: CalendarDay(2026, 12, 4), kilograms: 82),
    );
    await pumpWeekApp(tester, db);
    await showProgress(tester);
    await tapOn(tester, find.byKey(const Key('body_weight_card')));

    // 3M is picked first and leaves out the old weigh-in.
    expect(find.byKey(const Key('body_chart_range')), findsOneWidget);
    expect(find.byType(DayValueChart), findsOneWidget);
    int points() =>
        tester.widget<DayValueChart>(find.byType(DayValueChart)).points.length;
    expect(points(), 2);

    await tapOn(tester, find.byKey(const Key('body_range_all')));
    expect(points(), 3);

    // One weigh-in in a month is too few to draw.
    await tapOn(tester, find.byKey(const Key('body_range_month')));
    expect(find.byType(DayValueChart), findsNothing);
    expect(find.byKey(const Key('body_chart_too_few')), findsOneWidget);
    // The weigh-ins themselves are all still listed.
    expect((await weights.all()).length, 3);
    await closeApp(tester);
  });
}
