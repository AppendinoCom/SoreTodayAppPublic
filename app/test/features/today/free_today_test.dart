import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/onboarding/onboarding_profile.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

import '../../support/app_harness.dart';
import '../../support/test_database.dart';
import '../../support/under_bars.dart';

/// Scrolls the screen's list until [finder] is built, then into view.
Future<void> reveal(WidgetTester tester, Finder finder) async {
  final list = find.byType(Scrollable).first;
  for (var step = 0; step < 40 && finder.evaluate().isEmpty; step++) {
    await tester.drag(list, const Offset(0, -200));
    await tester.pump();
  }
  await revealClear(tester, finder);
}

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    // Past the first start, with nothing done yet.
    await SettingsRepository(db).put(OnboardingProfile.keyCompleted, true);
  });
  tearDown(() => db.close());

  Finder key(String value) => find.byKey(ValueKey(value));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await reveal(tester, finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('an empty Today welcomes, offers a program or an empty '
      'workout, and adds only the "Get started" list', (tester) async {
    await pumpApp(tester, db, firstStart: true);
    expect(key('today_hero_first_run'), findsOneWidget);
    expect(key('today_pick_program'), findsOneWidget);
    expect(key('today_start_empty'), findsOneWidget);

    await reveal(tester, find.text('Get started'));
    expect(find.text('0 of 4 done'), findsOneWidget);
    for (final task in ['setUpGym', 'pickPlan', 'importHistory']) {
      expect(key('gs_$task'), findsOneWidget);
    }
    await reveal(tester, key('gs_firstWorkout'));
    expect(key('gs_firstWorkout'), findsOneWidget);

    // Nothing to look back on yet: no week, no import row next to the
    // list.
    expect(key('week_strip'), findsNothing);
    expect(key('today_import'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the list ticks off what is done and can be hidden', (
    tester,
  ) async {
    await SettingsRepository(db)
        .put(OnboardingProfile.keyHistory, HistorySource.fresh.name);
    await pumpApp(tester, db, firstStart: true);
    expect(find.text('1 of 4 done'), findsOneWidget);
    expect(
      find.descendant(of: key('gs_importHistory'), matching: find.text('Done')),
      findsOneWidget,
    );

    await tap(tester, key('gs_hide'));
    expect(find.text('Get started'), findsNothing);
    final profile = OnboardingProfile.fromMap(
      await SettingsRepository(db).all(),
    );
    expect(profile.isChecklistDismissed, isTrue);
  });

  testWidgets('with the list hidden, import stays a quiet row', (tester) async {
    await SettingsRepository(db)
        .put(OnboardingProfile.keyChecklistDismissed, true);
    await pumpApp(tester, db, firstStart: true);
    expect(find.text('Get started'), findsNothing);
    await tap(tester, key('today_import'));
    expect(find.text('Import from another app'), findsOneWidget);
    expect(find.text('Hevy'), findsOneWidget);
    expect(find.text('SoreToday (old app)'), findsOneWidget);
    expect(find.text("I'm starting fresh"), findsNothing);
  });

  testWidgets('the gym row leads to a new gym', (tester) async {
    await pumpApp(tester, db, firstStart: true);
    await tap(tester, key('gs_setUpGym'));
    expect(find.text('Large gym'), findsWidgets);
  });

  for (final dark in [false, true]) {
    testWidgets(
      'fits a small phone with large text (${dark ? 'dark' : 'light'})',
      (tester) async {
        if (dark) {
          await SettingsRepository(db)
              .put(AppPrefs.keyThemeMode, AppThemeMode.dark.name);
        }
        await SettingsRepository(db).put(OnboardingProfile.keyCompleted, null);
        tester.platformDispatcher.textScaleFactorTestValue = 1.6;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpApp(tester, db, firstStart: true);
        // iPhone 13 mini.
        tester.view.physicalSize = const Size(1125, 2436);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Through every step of the first start to Today, Wellness on
        // too, so the check-in shows as well.
        await tap(tester, key('ob_language_continue'));
        await tap(tester, key('ob_begin'));
        await tap(tester, key('focus_card_workouts'));
        await tap(tester, key('focus_wellness_switch'));
        expect(tester.takeException(), isNull);
        await tap(tester, key('ob_focus_continue'));
        // Goal, experience, days, place, check-in, history.
        for (var step = 0; step < 6; step++) {
          expect(tester.takeException(), isNull);
          await tap(tester, key('ob_skip'));
        }
        // Where the data lives: three cards that fit at this size too.
        expect(tester.takeException(), isNull);
        await tap(tester, key('data_home_device'));
        expect(find.text('How do you want to start?'), findsOneWidget);
        await tap(tester, key('ob_skip'));
        expect(key('today_hero_first_run'), findsOneWidget);
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('the Wellness path fits a small phone with large text '
        '(${dark ? 'dark' : 'light'})', (tester) async {
      if (dark) {
        await SettingsRepository(db)
            .put(AppPrefs.keyThemeMode, AppThemeMode.dark.name);
      }
      await SettingsRepository(db).put(OnboardingProfile.keyCompleted, null);
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(tester, db, firstStart: true);
      tester.view.physicalSize = const Size(1125, 2436);
      await tester.pumpAndSettle();
      await tap(tester, key('ob_language_continue'));
      await tap(tester, key('ob_begin'));
      await tap(tester, key('focus_card_wellness'));
      expect(tester.takeException(), isNull);
      await tap(tester, key('ob_focus_continue'));
      // Check-in, then the sleep goal.
      expect(tester.takeException(), isNull);
      await tap(tester, key('ob_skip'));
      expect(tester.takeException(), isNull);
      await tap(tester, key('ob_sleep_goal_more'));
      await tap(tester, key('ob_sleep_goal_continue'));
      expect(tester.takeException(), isNull);
      await tap(tester, key('data_home_device'));
      expect(find.text("You're set"), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tap(tester, key('ob_open_today'));
      expect(tester.takeException(), isNull);
    });
  }
}
