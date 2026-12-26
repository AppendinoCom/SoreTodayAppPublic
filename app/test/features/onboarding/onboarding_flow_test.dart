import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/gym_repository.dart';
import 'package:soretoday/data/notification_permission.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/gym/gym_presets.dart';
import 'package:soretoday/domain/onboarding/onboarding_profile.dart';
import 'package:soretoday/domain/profile/training_profile.dart';
import 'package:soretoday/domain/rest/rest_alerts_offer.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/generate/generate_screen.dart';
import 'package:soretoday/features/workout/workout_screen.dart';

import '../../support/app_harness.dart';
import '../../support/fake_notification_permission.dart';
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

const _welcomeLine = 'Train, rest and recover by your own numbers.';

void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  Future<OnboardingProfile> stored() async =>
      OnboardingProfile.fromMap(await SettingsRepository(db).all());

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await reveal(tester, finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder key(String value) => find.byKey(ValueKey(value));

  /// Picks Workouts, Wellness switch off, on the focus question.
  Future<void> chooseWorkouts(WidgetTester tester) async {
    await tap(tester, find.byKey(const Key('focus_card_workouts')));
    await tap(tester, key('ob_focus_continue'));
  }

  testWidgets('a fresh install greets the lifter and can skip it all', (
    tester,
  ) async {
    await pumpApp(tester, db, firstStart: true);
    // The language comes first, the phone's picked already.
    expect(find.text('Which language do you want?'), findsOneWidget);
    expect(key('language_English'), findsOneWidget);
    await tap(tester, key('ob_language_continue'));
    expect(find.text(_welcomeLine), findsOneWidget);
    // Neutral: no workout pitch before the focus question (O1).
    expect(find.text('Follow a program'), findsNothing);
    expect(find.text('Get a smart workout'), findsNothing);

    await tap(tester, find.text('Skip setup'));
    expect(find.text(_welcomeLine), findsNothing);
    expect(find.byKey(const Key('today_hero_first_run')), findsOneWidget);
    expect((await stored()).isCompleted, isTrue);

    // Once done, it never opens on its own again.
    await pumpApp(tester, db, firstStart: true);
    expect(find.text(_welcomeLine), findsNothing);
    expect(find.text('Get started'), findsOneWidget);
  });

  testWidgets('the questions are kept, one tap each, and Back returns', (
    tester,
  ) async {
    await pumpApp(tester, db, firstStart: true);
    await tap(tester, key('ob_language_continue'));
    await tap(tester, key('ob_begin'));
    await chooseWorkouts(tester);
    expect(find.text('What is your main goal?'), findsOneWidget);

    await tap(tester, key('ob_goal_buildMuscle'));
    expect(find.text('How long have you been lifting?'), findsOneWidget);
    expect((await stored()).goal, TrainingGoal.buildMuscle);

    // Back shows the answer already given.
    await tap(tester, key('ob_back'));
    expect(find.text('What is your main goal?'), findsOneWidget);
    expect(
      find.descendant(
        of: key('ob_goal_buildMuscle'),
        matching: find.byIcon(Icons.check_circle_rounded),
      ),
      findsOneWidget,
    );
    await tap(tester, key('ob_goal_getStronger'));
    expect((await stored()).goal, TrainingGoal.getStronger);

    await tap(tester, key('ob_exp_intermediate'));
    // Skipping a question leaves it unanswered and moves on.
    await tap(tester, key('ob_skip'));
    expect(find.text('Where do you train?'), findsOneWidget);
    final profile = await stored();
    expect(profile.experience, ExperienceLevel.intermediate);
    expect(profile.daysPerWeek, isNull);
    expect(profile.isCompleted, isFalse);
    // The answers are the training profile's: the Smart workout reads
    // them from there.
    final training = TrainingProfile.fromJson(
      (await SettingsRepository(db).all())[TrainingProfile.settingsKey],
    );
    expect(training.goal, TrainingGoal.getStronger);
    expect(training.level, ExperienceLevel.intermediate);
  });

  testWidgets('where they train sets up their gym, once', (tester) async {
    await SettingsRepository(db).put(OnboardingProfile.keyStep, 'place');
    await pumpApp(tester, db, firstStart: true);
    expect(find.text('Where do you train?'), findsOneWidget);

    await tap(tester, key('ob_place_homeGym'));
    // In Workouts focus the history follows where they train.
    expect(find.text('Bring your history'), findsOneWidget);
    var gyms = await GymRepository(db).all();
    expect(gyms.single.name, 'Home gym');
    final prefs = AppPrefs.fromMap(await SettingsRepository(db).all());
    expect(prefs.activeGymId, gyms.single.id);

    // Changing the answer changes that gym instead of adding one.
    await tap(tester, key('ob_back'));
    await tap(tester, key('ob_place_bodyweight'));
    gyms = await GymRepository(db).all();
    expect(gyms.single.name, 'Bodyweight');
    expect(gyms.single.equipment, GymPreset.bodyweight.equipment);
  });

  testWidgets('a first start left half-way opens where it was left', (
    tester,
  ) async {
    await pumpApp(tester, db, firstStart: true);
    await tap(tester, key('ob_language_continue'));
    await tap(tester, key('ob_begin'));
    await chooseWorkouts(tester);
    await tap(tester, key('ob_goal_loseFat'));
    await tap(tester, key('ob_exp_beginner'));
    expect(find.text('How many days a week can you train?'), findsOneWidget);

    // The app is closed and opened again.
    await pumpApp(tester, db, firstStart: true);
    expect(find.text('How many days a week can you train?'), findsOneWidget);
    await tap(tester, key('ob_days_3'));
    expect((await stored()).daysPerWeek, 3);
  });

  testWidgets('history explains each app, or starts fresh', (tester) async {
    await SettingsRepository(db).put(OnboardingProfile.keyStep, 'history');
    await pumpApp(tester, db, firstStart: true);
    for (final app in [
      ...['Hevy', 'Strong', 'FitNotes', 'Fitbod', 'SoreToday (old app)'],
    ]) {
      expect(find.text(app), findsOneWidget);
    }
    expect(find.text("I'm starting fresh"), findsOneWidget);

    await tap(tester, key('src_hevy'));
    expect(find.textContaining('Export Workouts'), findsOneWidget);
    expect(key('src_choose_file'), findsOneWidget);
    await tap(tester, key('src_strong'));
    expect(find.textContaining('Export Strong Data'), findsOneWidget);
    expect(find.textContaining('Export Workouts'), findsNothing);

    await tap(tester, key('src_fresh'));
    expect(find.text('Where your data lives'), findsOneWidget);
    await tap(tester, key('data_home_device'));
    expect(find.text('How do you want to start?'), findsOneWidget);
    expect((await stored()).historySource, HistorySource.fresh);
  });

  testWidgets('starting a workout ends the first start in the workout', (
    tester,
  ) async {
    await SettingsRepository(db).put(OnboardingProfile.keyStep, 'start');
    await pumpApp(tester, db, firstStart: true);
    await tap(tester, key('ob_start_workout'));
    expect(find.byType(WorkoutScreen), findsOneWidget);
    expect((await stored()).isCompleted, isTrue);
    expect(await db.select(db.workouts).get(), hasLength(1));
  });

  testWidgets('the end of the first start offers rest alerts once, with '
      'a way to decline', (tester) async {
    final permission = FakeNotificationPermission(granted: false);
    await SettingsRepository(db).put(OnboardingProfile.keyStep, 'start');
    await pumpApp(
      tester,
      db,
      firstStart: true,
      overrides: [notificationPermissionProvider.overrideWithValue(permission)],
    );
    await tap(tester, key('ob_start_workout'));
    expect(find.text('Rest timer alerts'), findsOneWidget);
    expect(find.textContaining('when your rest is over'), findsOneWidget);
    await tap(tester, find.text('Not now'));

    expect(find.byType(WorkoutScreen), findsOneWidget);
    expect(permission.requests, 0);
    expect((await SettingsRepository(db).all())[restAlertsAskedKey], isTrue);
  });

  testWidgets('a routine of their own ends in the routine editor', (
    tester,
  ) async {
    await SettingsRepository(db).put(OnboardingProfile.keyStep, 'start');
    await pumpApp(tester, db, firstStart: true);
    await tap(tester, key('ob_start_routine'));
    expect(find.text('New routine'), findsWidgets);
    expect((await stored()).isCompleted, isTrue);
    expect((await stored()).startChoice, StartChoice.routine);
  });

  testWidgets('any other start keeps Today\'s first card on a program and '
      'an empty workout', (tester) async {
    await SettingsRepository(db).put(OnboardingProfile.keyCompleted, true);
    await SettingsRepository(db)
        .put(OnboardingProfile.keyStart, StartChoice.routine.name);
    await pumpApp(tester, db, firstStart: true);
    expect(key('today_first_smart'), findsNothing);
    expect(key('today_start_empty'), findsOneWidget);
  });

  testWidgets('a Smart workout ends the first start on today\'s Smart '
      'workout, and Today leads with it until the first workout', (
    tester,
  ) async {
    await SettingsRepository(db).put(OnboardingProfile.keyStep, 'start');
    await pumpApp(tester, db, firstStart: true);
    // Four ways to begin, the Smart workout after the program.
    final order = [
      for (final id in ['program', 'smart', 'routine', 'workout'])
        tester.getTopLeft(key('ob_start_$id')).dy,
    ];
    expect(order, [...order]..sort());
    expect(find.text('Get a smart workout'), findsOneWidget);

    await tap(tester, key('ob_start_smart'));
    expect(find.byType(GenerateScreen), findsOneWidget);
    final profile = await stored();
    expect(profile.isCompleted, isTrue);
    expect(profile.startChoice, StartChoice.smart);

    // Back on Today, nothing trained yet: the Smart workout leads.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(key('today_first_smart'), findsOneWidget);
    expect(key('today_start_empty'), findsNothing);
  });

  testWidgets('a device with training on it is never sent through it', (
    tester,
  ) async {
    await seedFixture(db);
    await pumpApp(tester, db, firstStart: true);
    expect(find.text(_welcomeLine), findsNothing);
    final profile = await stored();
    expect(profile.isCompleted, isTrue);
    // Nor is a lifter who knows the app given the "Get started" list.
    expect(profile.isChecklistDismissed, isTrue);
  });

  testWidgets('Settings runs the setup again', (tester) async {
    await seedFixture(db);
    await pumpApp(tester, db, firstStart: true);
    await tap(tester, find.text('Profile'));
    await tap(tester, key('settings_setup_again'));
    // The language is chosen by then and not asked again.
    expect(find.text(_welcomeLine), findsOneWidget);
    await tap(tester, key('ob_begin'));
    expect(find.text('What do you want from Sore Today?'), findsOneWidget);
  });
}
