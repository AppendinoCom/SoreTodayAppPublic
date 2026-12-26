import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/health/health_log.dart';
import 'package:soretoday/data/health/health_providers.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/onboarding/onboarding_profile.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

import '../../support/app_harness.dart';
import '../../support/fake_health_store.dart';
import '../../support/free_app.dart';
import '../../support/test_database.dart';

Finder _key(String value) => find.byKey(ValueKey(value));

Future<void> _tap(WidgetTester tester, Finder finder) => tapOn(tester, finder);

/// The progress bar's share of the path, as on screen.
double? _progress(WidgetTester tester) => tester
    .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
    .value;

void main() {
  late AppDatabase db;
  late FakeHealthStore health;

  setUp(() {
    db = testDatabase();
    health = FakeHealthStore();
  });
  tearDown(() => db.close());

  Future<Map<String, Object?>> settings() => SettingsRepository(db).all();
  Future<AppPrefs> prefs() async => AppPrefs.fromMap(await settings());
  Future<OnboardingProfile> profile() async =>
      OnboardingProfile.fromMap(await settings());

  Future<void> start(WidgetTester tester, {bool withHealth = true}) => pumpApp(
    tester,
    db,
    firstStart: true,
    overrides: [if (withHealth) healthStoreProvider.overrideWithValue(health)],
  );

  Future<void> toFocus(WidgetTester tester) async {
    await start(tester);
    await _tap(tester, _key('ob_language_continue'));
    await _tap(tester, _key('ob_begin'));
  }

  group('O2, the focus question', () {
    testWidgets('nothing is picked at first, and Continue waits for a '
        'pick', (tester) async {
      await toFocus(tester);
      expect(find.text('What do you want from Sore Today?'), findsOneWidget);
      expect(
        find.text('You can change this any time in Profile.'),
        findsOneWidget,
      );
      final button = tester.widget<FilledButton>(_key('ob_focus_continue'));
      expect(button.onPressed, isNull);
      // No Skip: the choice is a real one.
      expect(_key('ob_skip'), findsNothing);
      // The workout points live on the Workouts card, shown once picked.
      expect(find.text('Also track sleep and recovery'), findsNothing);
    });

    testWidgets('the progress bar counts the path picked, and the switch '
        'under Workouts adds Wellness', (tester) async {
      await toFocus(tester);
      await _tap(tester, _key('focus_card_workouts'));
      expect(find.text('Also track sleep and recovery'), findsOneWidget);
      expect(_progress(tester), 1 / 8);

      await _tap(tester, _key('focus_wellness_switch'));
      expect(_progress(tester), 1 / 10);

      await _tap(tester, _key('focus_card_wellness'));
      expect(_progress(tester), 1 / 6);
      expect(find.text('Also track sleep and recovery'), findsNothing);

      // Nothing is kept before Continue.
      expect((await settings()).containsKey(AppFocus.key), isFalse);
    });

    testWidgets('Back on a later step shows the answer given', (tester) async {
      await toFocus(tester);
      await _tap(tester, _key('focus_card_wellness'));
      await _tap(tester, _key('ob_focus_continue'));
      expect(_key('wg_connect'), findsOneWidget);
      await _tap(tester, _key('ob_back'));
      final button = tester.widget<FilledButton>(_key('ob_focus_continue'));
      expect(button.onPressed, isNotNull);
      // The Wellness card is the one open, with its points.
      expect(find.text('Sleep and bedtime'), findsOneWidget);
    });
  });

  testWidgets('Workouts: the same questions and the same stored answers '
      'as before, with the focus kept and the guide marked seen', (
    tester,
  ) async {
    await toFocus(tester);
    await _tap(tester, _key('focus_card_workouts'));
    await _tap(tester, _key('ob_focus_continue'));
    expect(find.text('What is your main goal?'), findsOneWidget);
    await _tap(tester, _key('ob_goal_buildMuscle'));
    await _tap(tester, _key('ob_exp_beginner'));
    await _tap(tester, _key('ob_days_3'));
    await _tap(tester, _key('ob_place_homeGym'));
    // No Wellness guide between the place and the history any more.
    expect(find.text('Bring your history'), findsOneWidget);
    await _tap(tester, _key('src_fresh'));
    // Where the data lives: the last question, no Skip, this phone kept.
    expect(find.text('Where your data lives'), findsOneWidget);
    expect(_key('ob_skip'), findsNothing);
    await _tap(tester, _key('data_home_device'));
    expect(find.text('How do you want to start?'), findsOneWidget);
    await _tap(tester, _key('ob_start_routine'));

    final answers = await profile();
    expect(answers.goal, TrainingGoal.buildMuscle);
    expect(answers.experience, ExperienceLevel.beginner);
    expect(answers.daysPerWeek, 3);
    expect(answers.historySource, HistorySource.fresh);
    expect(answers.isCompleted, isTrue);
    expect(answers.resumeStep, isNull);
    final stored = await prefs();
    expect(stored.focus, AppFocus.workouts);
    expect(stored.wellness.enabled, isFalse);
    expect(stored.wellness.guideSeen, isTrue);
    expect(stored.wellness.dailyCheckIn, isFalse);
    expect(health.accessAsks, 0);
  });

  testWidgets('Workouts + Wellness: the guide\'s connect and check-in '
      'pages after where they train, asking to write as before', (
    tester,
  ) async {
    await toFocus(tester);
    await _tap(tester, _key('focus_card_workouts'));
    await _tap(tester, _key('focus_wellness_switch'));
    await _tap(tester, _key('ob_focus_continue'));
    expect((await prefs()).wellness.enabled, isTrue);
    for (var i = 0; i < 4; i++) {
      await _tap(tester, _key('ob_skip'));
    }
    expect(find.text('Writes your workouts and body weight'), findsOneWidget);
    await _tap(tester, _key('wg_connect'));
    expect(health.accessAsksWithWellness, 1);
    expect(health.readOnlyAccessAsks, 0);

    expect(find.text('Check in each morning'), findsOneWidget);
    expect(_key('ob_check_in_where'), findsOneWidget);
    await _tap(tester, _key('wg_check_in_on'));
    expect(find.text('Bring your history'), findsOneWidget);

    final stored = await prefs();
    expect(stored.focus, AppFocus.workouts);
    expect(stored.wellnessActive, isTrue);
    expect(stored.wellness.dailyCheckIn, isTrue);
    expect(stored.wellness.guideSeen, isTrue);
  });

  group('Wellness', () {
    Future<void> toWellness(WidgetTester tester) async {
      await toFocus(tester);
      await _tap(tester, _key('focus_card_wellness'));
      await _tap(tester, _key('ob_focus_continue'));
    }

    testWidgets('O4 asks to read only and says nothing is written back; '
        'O5, O6 and O7 follow and Today opens with three tabs', (tester) async {
      await toWellness(tester);
      final stored = await prefs();
      expect(stored.focus, AppFocus.wellness);
      expect(stored.wellness.enabled, isTrue);
      expect(stored.wellness.guideSeen, isTrue);

      expect(
        find.text(
          'Sore Today reads your sleep, heart rate, HRV and activity. '
          'Nothing is written back.',
        ),
        findsOneWidget,
      );
      expect(find.text('Writes your workouts and body weight'), findsNothing);
      await _tap(tester, _key('wg_connect'));
      expect(health.readOnlyAccessAsks, 1);
      expect(health.accessAsksWithWellness, 1);
      expect(await HealthLog(db).since(HealthRecordKind.readOnly), isNotNull);

      // Connected: the check-in is offered, off unless turned on.
      expect(
        find.textContaining('Without a watch, add your bedtime'),
        findsOneWidget,
      );
      expect(_key('wg_check_in_skip'), findsOneWidget);
      expect(find.text('Not now'), findsNothing);
      await _tap(tester, _key('wg_check_in_skip'));

      expect(find.text('Your sleep goal'), findsOneWidget);
      expect(find.text('8 h'), findsOneWidget);
      await _tap(tester, _key('ob_sleep_goal_more'));
      await _tap(tester, _key('ob_sleep_goal_more'));
      expect(find.text('8 h 30'), findsOneWidget);
      await _tap(tester, _key('ob_sleep_goal_continue'));

      expect(find.text('Where your data lives'), findsOneWidget);
      await _tap(tester, _key('data_home_device'));
      expect(find.text("You're set"), findsOneWidget);
      expect(_key('ob_skip'), findsNothing);
      expect(find.text('Morning check-in'), findsOneWidget);
      expect(find.text('Your normal takes about a week'), findsOneWidget);
      await _tap(tester, _key('ob_open_today'));

      final done = await prefs();
      expect(done.wellness.sleepGoalMinutes, 510);
      expect(done.wellness.dailyCheckIn, isFalse);
      expect((await profile()).isCompleted, isTrue);
      // Today, Wellness and Profile only.
      expect(find.text('Progress'), findsNothing);
      expect(find.text('Profile'), findsOneWidget);
    });

    testWidgets('without a source the check-in is on unless refused, and '
        'skipping keeps it on', (tester) async {
      await toWellness(tester);
      await _tap(tester, _key('wg_connect_skip'));
      expect(health.accessAsks, 0);
      expect(find.text('Not now'), findsOneWidget);
      await _tap(tester, _key('ob_skip'));
      expect((await prefs()).wellness.dailyCheckIn, isTrue);

      // Skipped, the sleep goal keeps its default.
      await _tap(tester, _key('ob_skip'));
      await _tap(tester, _key('data_home_device'));
      expect(find.text("You're set"), findsOneWidget);
      expect(find.text('First check-in tomorrow morning'), findsOneWidget);
      expect(find.text('Not connected'), findsOneWidget);
      expect((await prefs()).wellness.sleepGoalMinutes, 480);
    });

    testWidgets('Not now on the check-in turns it off', (tester) async {
      await toWellness(tester);
      await _tap(tester, _key('wg_connect_skip'));
      await _tap(tester, _key('wg_check_in_skip'));
      expect((await prefs()).wellness.dailyCheckIn, isFalse);
      expect(find.text('Your sleep goal'), findsOneWidget);
    });

    testWidgets('a phone without a health store goes from the question '
        'to the check-in', (tester) async {
      await start(tester, withHealth: false);
      await _tap(tester, _key('ob_language_continue'));
      await _tap(tester, _key('ob_begin'));
      await _tap(tester, _key('focus_card_wellness'));
      expect(_progress(tester), 1 / 5);
      await _tap(tester, _key('ob_focus_continue'));
      expect(find.text('Check in each morning'), findsOneWidget);
    });
  });

  group('resuming (APP_FOCUS.md 1.2)', () {
    testWidgets('a Wellness first start opens at its stored step', (
      tester,
    ) async {
      await SettingsRepository(db).put(AppFocus.key, 'wellness');
      await SettingsRepository(db).put(OnboardingProfile.keyStep, 'sleepGoal');
      await start(tester);
      expect(find.text('Your sleep goal'), findsOneWidget);
      await _tap(tester, _key('ob_back'));
      expect(find.text('Check in each morning'), findsOneWidget);
    });

    testWidgets('a step of the old guide opens at the beginning', (
      tester,
    ) async {
      await SettingsRepository(db).put(OnboardingProfile.keyStep, 'wellness');
      await start(tester);
      expect(find.text('Which language do you want?'), findsOneWidget);
    });

    testWidgets('a training question left in Workouts resumes there', (
      tester,
    ) async {
      await SettingsRepository(db).put(OnboardingProfile.keyStep, 'days');
      await start(tester);
      expect(find.text('How many days a week can you train?'), findsOneWidget);
    });
  });
}
