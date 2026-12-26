import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/wellness/check_in_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/readiness_advice.dart';
import 'package:soretoday/domain/wellness/tonight.dart';
import 'package:soretoday/features/wellness/today/day_text.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../wellness/readiness_harness.dart';
import 'wellness_today_harness.dart';

/// Today in Wellness focus: the advice copy (docs/APP_FOCUS.md 3.3), the
/// Tonight and Activity switches (decision 8), Log an activity (part 7),
/// a workout left open (part 6), and Workouts focus left as it was.
void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
  });
  tearDown(() => db.close());

  Future<void> openWellnessSettings(WidgetTester tester) async {
    GoRouter.of(tester.element(find.byKey(const Key('today_list'))))
        .push(wellnessSettingsRoute);
    await tester.pumpAndSettle();
  }

  testWidgets('the day line in the new wording, the bedtime in the debt', (
    tester,
  ) async {
    final lines = <String?>[];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            final l10n = AppLocalizations.of(context);
            const at = Tonight(neededMinutes: 500, debtMinutes: 150);
            const by = Tonight(
              neededMinutes: 500,
              debtMinutes: 150,
              bedtimeMinute: 22 * 60 + 20,
            );
            lines
              ..clear()
              ..addAll([
                for (final line in ReadinessLine.values)
                  dayLineText(l10n, line, by, context),
                dayLineText(l10n, ReadinessLine.sleepDebt, at, context),
              ]);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(lines, [
      'Your body is signalling strain. Keep today easy and sleep early.',
      'Low readiness. A light day and an early night help most.',
      'Low readiness. A light day and an early night help most.',
      'A big week behind you. Recovery is the priority today.',
      "You're short on sleep. Aim for bed by 10:20 pm.",
      'Back to high. A good day for a harder effort.',
      // Moderate and High lines are never said in Wellness focus.
      null, null, null, null, null, null,
      "You're short on sleep. An early night helps most.",
    ]);
  });

  testWidgets('a Low morning shows its line on the hero', (tester) async {
    await wellnessFocus(db);
    await CheckInRepository(db).save(
      CheckIn(
        day: readinessToday,
        rested: 1,
        soreness: 3,
        stress: 5,
        answeredAt: trainingNow,
        bedtime: const ClockTime(2, 30),
        wakeTime: const ClockTime(6, 0),
        sleepQuality: 1,
      ),
    );
    await pumpWellnessToday(tester, db);
    expect(find.text('Low'), findsOneWidget);
    expect(
      find.text('Low readiness. A light day and an early night help most.'),
      findsOneWidget,
    );
  });

  testWidgets('Tonight and Activity today have their own switches, shown in '
      'Wellness focus only, and hide their cards', (tester) async {
    await wellnessFocus(db);
    await connectHealth(db);
    await watchNights(db);
    await pumpWellnessToday(tester, db);
    expect(find.byKey(const Key('wellness_tonight')), findsOneWidget);

    await openWellnessSettings(tester);
    final tonight = find.byKey(const Key('settings_wellness_tonight'));
    // Below the check-in reminder's rows, which the list builds as they
    // come.
    await tester.scrollUntilVisible(
      find.byKey(const Key('settings_wellness_activity')),
      200,
      scrollable: find.descendant(
        of: find.byKey(const Key('wellness_settings')),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    expect(tonight, findsOneWidget);
    expect(find.byKey(const Key('settings_wellness_activity')), findsOneWidget);
    await tapOn(tester, tonight);
    await tapOn(tester, find.byKey(const Key('settings_wellness_activity')));
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wellness_tonight')), findsNothing);
    expect(find.byKey(const Key('wellness_activity')), findsNothing);
    expect(find.byKey(const Key('wellness_body')), findsOneWidget);
  });

  testWidgets('Workouts focus: no Tonight or Activity switch', (tester) async {
    await wellnessOn(db, checkIn: true);
    await pumpWellnessToday(tester, db);
    await openWellnessSettings(tester);
    expect(find.byKey(const Key('settings_wellness_soreness')), findsOneWidget);
    expect(find.byKey(const Key('settings_wellness_tonight')), findsNothing);
    expect(find.byKey(const Key('settings_wellness_activity')), findsNothing);
  });

  testWidgets('Wellness focus: Training load and Muscle recovery say they '
      'are shown with logged or imported activity', (tester) async {
    await wellnessFocus(db);
    await pumpWellnessToday(tester, db);
    await openWellnessSettings(tester);
    for (final key in [
      'settings_wellness_load',
      'settings_wellness_recovery',
    ]) {
      await tester.ensureVisible(find.byKey(Key(key)));
      expect(
        find.descendant(
          of: find.byKey(Key(key)),
          matching: find.text(
            'Shown when you have logged or imported activity',
          ),
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('Workouts focus: Training load keeps its own hint', (
    tester,
  ) async {
    await wellnessOn(db, checkIn: true);
    await pumpWellnessToday(tester, db);
    await openWellnessSettings(tester);
    await tester.ensureVisible(find.byKey(const Key('settings_wellness_load')));
    expect(find.text('The Strain dial and the load card'), findsOneWidget);
    expect(
      find.text('Shown when you have logged or imported activity'),
      findsNothing,
    );
  });

  testWidgets('Wellness focus: Readiness on Today off still shows the hero, '
      'and Profile has no such switch', (tester) async {
    await wellnessFocus(db, more: {WellnessPrefs.keyReadinessOnToday: false});
    await connectHealth(db);
    await watchNights(db);
    await pumpWellnessToday(tester, db);
    expect(todayCards(tester).first, 'DayScoreHero');
    expect(find.text('READINESS'), findsOneWidget);

    await openWellnessSettings(tester);
    expect(find.byKey(const Key('settings_wellness_readiness')), findsNothing);
  });

  testWidgets('Wellness focus: the scores switch still hides the numbers', (
    tester,
  ) async {
    await wellnessFocus(db, more: {WellnessPrefs.keyScores: false});
    await connectHealth(db);
    await watchNights(db);
    await pumpWellnessToday(tester, db);
    expect(todayCards(tester), isNot(contains('DayScoreHero')));
    expect(find.text('READINESS'), findsNothing);
  });

  testWidgets('Workouts focus Today stays as it is: the workout Today with '
      'its Readiness card, no Wellness focus card', (tester) async {
    await wellnessOn(db, checkIn: true);
    await connectHealth(db);
    await watchNights(db);
    await pumpWellnessToday(tester, db);
    expect(find.byKey(const Key('today_readiness')), findsOneWidget);
    expect(find.byKey(const Key('gym_chip')), findsOneWidget);
    expect(find.byKey(const Key('wellness_today')), findsNothing);
    expect(find.byKey(const Key('wellness_tonight')), findsNothing);
    expect(find.byKey(const Key('wellness_activity')), findsNothing);
  });

  testWidgets('Log an activity opens the cardio log sheet, which says live '
      'tracking is in Workouts focus', (tester) async {
    await wellnessFocus(db);
    await connectHealth(db);
    await watchNights(db);
    await pumpWellnessToday(tester, db);
    await tapOn(tester, find.byKey(const Key('wellness_log_activity')));
    expect(find.byKey(const Key('cardio_log_save')), findsOneWidget);
    expect(find.text('Track it live in Workouts focus'), findsOneWidget);
  });

  testWidgets('a workout left open in Wellness focus (by sync): Today offers '
      'to end it and the in-progress bar stays hidden', (tester) async {
    await WorkoutRepository(db).saveAll([
      Workout(
        id: 'open',
        startedAt: trainingNow.subtract(const Duration(minutes: 20)),
        name: 'Push',
        exercises: const [],
      ),
    ]);
    await wellnessFocus(db);
    await pumpWellnessToday(tester, db);

    expect(todayCards(tester).first, 'OpenWorkoutCard');
    expect(find.byKey(const Key('workout_in_progress_bar')), findsNothing);
    await tapOn(tester, find.byKey(const Key('wellness_open_workout_end')));
    expect(find.byType(AlertDialog), findsOneWidget);
  });
}
