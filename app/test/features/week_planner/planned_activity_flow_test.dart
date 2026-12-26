import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/planned_session_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';
import 'package:soretoday/domain/week_planner/planner_input.dart';

import '../../support/activity_sheet.dart';
import '../../support/fitbod_app.dart';
import '../../support/reveal.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';

/// Saturday 5 December 2026 ([trainingNow]) and the Sunday after it.
final _saturday = CalendarDay(2026, 12, 5);
final _sunday = CalendarDay(2026, 12, 6);

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _tap(WidgetTester tester, String key) async {
  await reveal(tester, _key(key));
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
    await seedGymLibrary(db);
    await seedGyms(db, [homeGym, bigGym], active: bigGym);
  });
  tearDown(() => db.close());

  Future<List<PlannedSession>> stored() =>
      PlannedSessionRepository(db).week(_saturday);

  testWidgets('a run tomorrow is planned from Today in a few taps, and '
      'planning the week again keeps it', (tester) async {
    await SettingsRepository(db)
        .put(PlannerSettings.settingsKey, const PlannerSettings().toJson());
    await pumpFitbodApp(tester, db);
    await _tap(tester, 'wp_today_open');
    await _tap(tester, 'wp_add_activity');
    // Run and tomorrow are where the sheet starts.
    await tester.enterText(_key('act_km'), '10');
    await _tap(tester, 'act_effort_hard');
    await _tap(tester, 'act_save');

    final run = (await stored()).single;
    expect(run.fixed, isTrue);
    expect(run.day, _sunday);
    expect(run.activity!.type, ActivityType.run);
    expect(run.activity!.distanceKm, 10);
    expect(run.activity!.effort, Effort.hard);

    await reveal(tester, find.text('Run · 10 km'));
    expect(find.text('Run · 10 km'), findsOneWidget);
    await _tap(tester, 'wp_accept');
    await _tap(tester, 'wp_regenerate');
    final week = await stored();
    expect(week.where((s) => s.id == run.id), hasLength(1));
    expect(week.singleWhere((s) => s.id == run.id).day, _sunday);
    // Nothing else of the plan is on the day of the run.
    expect(week.where((s) => s.day == _sunday && !s.fixed), isEmpty);
    await closeApp(tester);
  });

  testWidgets('the Smart workout says it spares the legs for tomorrow\'s '
      'run, and plans as usual when asked', (tester) async {
    await PlannedSessionRepository(db).save(
      PlannedSession.ofActivity(
        id: 'run',
        day: _sunday,
        activity: const ActivityPlan(type: ActivityType.run, distanceKm: 10),
      ),
    );
    await pumpFitbodApp(tester, db);
    await pushRoute(tester, generateRoute);
    expect(_key('gen_ahead_run'), findsOneWidget);
    expect(find.text('Lighter on legs: Run · 10 km tomorrow'), findsOneWidget);

    await _tap(tester, 'gen_plan_as_usual');
    expect(_key('gen_ahead_reason'), findsNothing);
    expect(_key('gen_follow_plans'), findsOneWidget);
    await _tap(tester, 'gen_follow_plans');
    expect(_key('gen_ahead_reason'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a key ride every Sunday is planned in the same sheet, and '
      'one week of it is removed alone', (tester) async {
    await pumpFitbodApp(tester, db);
    // Without a week plan the Smart workout's screen adds it.
    await pushRoute(tester, generateRoute);
    await _tap(tester, 'gen_add_activity');
    await pickActivity(tester, 'Ride outside');
    final key = find.descendant(
      of: _key('act_importance'),
      matching: find.text('Key'),
    );
    await reveal(tester, key);
    await tester.tap(key);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'The 48 hours before it stay free of heavy work for what it loads.',
      ),
      findsOneWidget,
    );
    await _tap(tester, 'act_weekly');
    expect(find.text('Every Sunday'), findsOneWidget);
    await _tap(tester, 'act_save');
    await tester.pumpAndSettle(const Duration(seconds: 2));

    final first = (await stored()).single;
    expect(first.id, endsWith('@2026-12-06'));
    expect(first.importance, ActivityImportance.key);
    final repository = PlannedSessionRepository(db);
    final next = (await repository.week(_sunday.addDays(7))).single;
    expect(next.day, _sunday.addDays(7));
    expect(next.importance, ActivityImportance.key);
    await closeApp(tester);
  });

  testWidgets('the activity row and the day picked are what is saved', (
    tester,
  ) async {
    await pumpFitbodApp(tester, db);
    await pushRoute(tester, generateRoute);
    await _tap(tester, 'gen_add_activity');
    final wednesday = _saturday.addDays(4);
    await pickActivity(tester, 'Swim');
    await pickActivityDay(tester, 'Wednesday 9 December');
    await _tap(tester, 'act_save');
    await tester.pumpAndSettle(const Duration(seconds: 2));

    final swim = (await PlannedSessionRepository(db).week(wednesday)).single;
    expect(swim.day, wednesday);
    expect(swim.activity!.type, ActivityType.swim);
    await closeApp(tester);
  });
}
