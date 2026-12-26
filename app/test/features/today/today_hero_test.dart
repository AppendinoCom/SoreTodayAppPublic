import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/week_plan_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/onboarding/onboarding_profile.dart';
import 'package:soretoday/domain/week_plan/week_plan.dart';

import '../../support/app_harness.dart';
import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../../support/workout_builders.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

/// The filled buttons of Today's card: its one main action at most.
Finder _filledIn(String hero) => find.descendant(
  of: _key('today_hero_$hero'),
  matching: find.byWidgetPredicate((w) => w is FilledButton),
);

Future<void> _openSomethingElse(WidgetTester tester, String link) async {
  await reveal(tester, _key(link));
  await tester.tap(_key(link));
  await tester.pumpAndSettle();
  expect(_key('today_something_else_sheet'), findsOneWidget);
}

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await SettingsRepository(db).put(OnboardingProfile.keyCompleted, true);
  });
  tearDown(() => db.close());

  testWidgets('a program day: one Start, the first exercises, and the '
      'other choices in a sheet, skipping included', (tester) async {
    await seedFixture(db);
    await pumpApp(tester, db);
    expect(_key('today_hero_planned'), findsOneWidget);
    expect(_filledIn('planned'), findsOneWidget);
    expect(_key('today_start_day'), findsOneWidget);
    expect(_key('today_day_exercises'), findsOneWidget);
    expect(_key('today_mode'), findsNothing);
    expect(_key('week_strip'), findsOneWidget);

    await _openSomethingElse(tester, 'today_something_else');
    for (final choice in [
      'smart',
      'routine',
      'otherDay',
      'cardio',
      'empty',
      'skip',
    ]) {
      expect(_key('today_other_$choice'), findsOneWidget);
    }
  });

  testWidgets('at a large text size the card drops its preview and says '
      'only Start', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await seedTraining(db);
    await saveRoutine(db, upperRoutine);
    await WeekPlanRepository(db).savePlan(const WeekPlan({6: 'r.upper'}));
    await pumpTrainingApp(tester, db);
    expect(_key('today_hero_planned'), findsOneWidget);
    expect(_key('today_day_exercises'), findsNothing);
    expect(
      find.descendant(
        of: _key('today_start_day'),
        matching: find.text('Start'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await closeApp(tester);
  });

  testWidgets('a program day begun earlier is continued from the card', (
    tester,
  ) async {
    await seedFixture(db);
    await pumpApp(tester, db);
    expect(
      find.descendant(
        of: _key('today_start_day'),
        matching: find.text('Continue workout'),
      ),
      findsOneWidget,
    );
    // The card says it once: no second card for the same day below.
    expect(find.text('Continue workout'), findsOneWidget);
  });

  testWidgets('a routine planned today starts from the card; the sheet '
      'has no skipping', (tester) async {
    await seedTraining(db);
    await saveRoutine(db, upperRoutine);
    await WeekPlanRepository(db).savePlan(const WeekPlan({6: 'r.upper'}));
    await pumpTrainingApp(tester, db);
    expect(_key('today_hero_planned'), findsOneWidget);
    expect(_filledIn('planned'), findsOneWidget);
    expect(find.text('Upper'), findsWidgets);

    await _openSomethingElse(tester, 'today_something_else');
    expect(_key('today_other_skip'), findsNothing);
    await closeApp(tester);
  });

  testWidgets('a weekday the routine week leaves free is a rest day: '
      'recovery, nothing filled, training anyway in the sheet', (tester) async {
    await seedTraining(db);
    await saveRoutine(db, upperRoutine);
    await WeekPlanRepository(db).savePlan(const WeekPlan({1: 'r.upper'}));
    await pumpTrainingApp(tester, db);
    expect(_key('today_hero_rest'), findsOneWidget);
    expect(_filledIn('rest'), findsNothing);
    expect(_key('today_rest_legs'), findsOneWidget);
    expect(_key('today_up_next'), findsOneWidget);

    await _openSomethingElse(tester, 'today_train_anyway');
    expect(_key('today_other_skip'), findsNothing);
    await closeApp(tester);
  });

  testWidgets('nothing planned: the Smart workout, the routines with a '
      'start each, and an empty workout', (tester) async {
    await seedTraining(db);
    await saveRoutine(db, upperRoutine);
    await pumpTrainingApp(tester, db);
    expect(_key('today_hero_nothing_planned'), findsOneWidget);
    expect(_filledIn('nothing_planned'), findsOneWidget);
    expect(_key('today_smart_start'), findsOneWidget);
    await reveal(tester, _key('today_start_routine_r.upper'));
    expect(_key('today_start_routine_r.upper'), findsOneWidget);
    await reveal(tester, _key('today_start_empty'));
    expect(_key('today_start_empty'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a day done: what was done, the summary, what is next, and '
      'no Start', (tester) async {
    await seedTraining(db);
    await WorkoutRepository(db).saveAll([
      workoutOn(
        trainingNow,
        {
          'press': [loggedSet(80, 8), loggedSet(80, 8)],
        },
        id: 'today',
        lasted: const Duration(minutes: 50),
      ),
    ]);
    await pumpTrainingApp(tester, db);
    expect(_key('today_hero_done'), findsOneWidget);
    expect(_filledIn('done'), findsNothing);
    // The session, a tap from its detail.
    expect(_key('today_day_session_today'), findsOneWidget);
    expect(find.text('50 min · 2 sets · 1,280 kg'), findsOneWidget);
    expect(_key('today_start_day'), findsNothing);
    await closeApp(tester);
  });

  testWidgets('a workout in progress: the card continues it, and the '
      'floating bar gives way on Today only', (tester) async {
    await seedTraining(db);
    await WorkoutRepository(db).saveAll([
      workoutOn(trainingNow, {
        'press': [loggedSet(80, 8)],
      }, id: 'open'),
    ]);
    await pumpTrainingApp(tester, db);
    expect(_key('today_hero_in_progress'), findsOneWidget);
    expect(_filledIn('in_progress'), findsOneWidget);
    expect(_key('today_continue'), findsOneWidget);
    expect(_key('workout_in_progress_bar'), findsNothing);
    await reveal(tester, _key('today_end_workout'));
    expect(_key('today_end_workout'), findsOneWidget);

    await openTab(tester, 'Progress');
    expect(_key('workout_in_progress_bar'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('the first run: pick a program, the "Get started" list, no '
      'week yet', (tester) async {
    await pumpApp(tester, db, firstStart: true);
    expect(_key('today_hero_first_run'), findsOneWidget);
    expect(_filledIn('first_run'), findsOneWidget);
    expect(_key('today_pick_program'), findsOneWidget);
    await reveal(tester, find.text('Get started'));
    expect(find.text('Get started'), findsOneWidget);
    expect(_key('week_strip'), findsNothing);
  });
}
