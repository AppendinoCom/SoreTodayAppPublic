import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../wellness/readiness_harness.dart';
import 'wellness_today_harness.dart';

/// Today in Wellness focus, its five states (docs/APP_FOCUS.md 3.4).
void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
  });
  tearDown(() => db.close());

  testWidgets('T1: morning, watch data, the check-in open: the number with '
      'Check in, then Energy, Tonight, Activity, Body, This week', (
    tester,
  ) async {
    await wellnessFocus(db);
    await connectHealth(db);
    await watchNights(db);
    await pumpWellnessToday(tester, db);

    expect(todayCards(tester), [
      'DayScoreHero',
      'EnergyCard',
      'TonightCard',
      'ActivityDayCard',
      'BodyDayCard',
      'WellnessWeekCard',
    ]);
    expect(find.text('READINESS'), findsOneWidget);
    expect(find.text('How do you feel this morning?'), findsOneWidget);
    expect(find.byKey(const Key('wellness_day_line')), findsNothing);
    // No workout surface: no hero of the plan, no gym chip, no week strip.
    expect(find.byKey(const Key('today_something_else')), findsNothing);
    expect(find.byKey(const Key('week_strip')), findsNothing);
    expect(find.byKey(const Key('gym_chip')), findsNothing);

    await tapOn(tester, find.byKey(const Key('wellness_day_check_in')));
    expect(find.byKey(const Key('check_in_sheet')), findsOneWidget);
  });

  testWidgets('T2: checked in, a run imported: no Check in; the run with '
      'its Strain under Activity, the soreness answer under Body', (
    tester,
  ) async {
    await wellnessFocus(db);
    await connectHealth(db);
    await watchNights(db);
    await answerToday(db, soreness: 2);
    await importedRun(db);
    await pumpWellnessToday(tester, db);

    expect(find.byKey(const Key('wellness_day_check_in')), findsNothing);
    expect(find.byKey(const Key('wellness_activity')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('today_day_session_hk-run')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('wellness_activity_strain')), findsOneWidget);
    expect(find.byKey(const Key('wellness_body_soreness')), findsOneWidget);
    expect(find.text('Soreness  2 of 5', findRichText: true), findsOneWidget);
  });

  testWidgets('T3: the first day, nothing yet: the first morning with the '
      'O7 lines and Check in now; Body; no Tonight or week', (tester) async {
    await wellnessFocus(db);
    await connectHealth(db);
    await pumpWellnessToday(tester, db);

    expect(todayCards(tester), ['FirstMorningHero', 'BodyDayCard']);
    expect(find.text('Your first morning is tomorrow'), findsOneWidget);
    expect(find.byKey(const Key('ob_ready_health')), findsOneWidget);
    expect(find.text('First check-in tomorrow morning'), findsOneWidget);
    expect(find.text('Check in now'), findsOneWidget);
  });

  testWidgets('T3 with the check-in off: no Check in now', (tester) async {
    await wellnessFocus(db, checkIn: false);
    await connectHealth(db);
    await pumpWellnessToday(tester, db);

    expect(find.byKey(const Key('wellness_first_morning')), findsOneWidget);
    expect(find.text('Check in now'), findsNothing);
  });

  testWidgets('T4: no health source, check-in answered: the number from the '
      'check-in and the connect card; Not now puts it away', (tester) async {
    await wellnessFocus(db);
    await answerToday(db, soreness: 1, rested: 5, stress: 1);
    await pumpWellnessToday(tester, db);

    expect(find.text('From your check-in'), findsOneWidget);
    expect(find.text('Rested'), findsOneWidget);
    expect(find.byKey(const Key('wellness_connect')), findsOneWidget);
    expect(find.byKey(const Key('wellness_activity')), findsNothing);

    await tapOn(tester, find.byKey(const Key('wellness_connect_not_now')));
    expect(find.byKey(const Key('wellness_connect')), findsNothing);
    expect(
      (await SettingsRepository(db).all())[WellnessPrefs.keyConnectNotNow],
      readinessToday.toIso(),
    );
  });

  testWidgets('T4: the chip From your check-in is shown whole next to '
      'READINESS, not cut off', (tester) async {
    await wellnessFocus(db);
    await answerToday(db, soreness: 1, rested: 5, stress: 1);
    await pumpWellnessToday(tester, db);

    final chip = tester.renderObject<RenderParagraph>(
      find.text('From your check-in'),
    );
    expect(chip.didExceedMaxLines, isFalse);
  });

  testWidgets('T5: neither source nor check-in: the two ways to start and '
      'Body only; turning on the check-in leaves the setup', (tester) async {
    await wellnessFocus(db, checkIn: false);
    await pumpWellnessToday(tester, db);

    expect(todayCards(tester), ['SetupHero', 'BodyDayCard']);
    expect(
      find.text('Choose how Sore Today learns about your day'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('wellness_setup_connect')), findsOneWidget);

    await tapOn(tester, find.byKey(const Key('wellness_setup_check_in')));
    expect(find.byKey(const Key('wellness_setup')), findsNothing);
    expect(find.byKey(const Key('wellness_first_morning')), findsOneWidget);
  });
}
