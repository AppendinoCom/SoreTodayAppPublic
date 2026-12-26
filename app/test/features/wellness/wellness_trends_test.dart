import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/wellness/check_in_repository.dart';
import 'package:soretoday/features/wellness/biomarkers/marker_chart.dart';
import 'package:soretoday/features/wellness/readiness/readiness_providers.dart';
import 'package:soretoday/features/wellness/trends/day_screen.dart';
import 'package:soretoday/features/wellness/wellness_providers.dart';

import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../today/wellness_today_harness.dart';
import 'readiness_harness.dart';
import 'wellness_trends_harness.dart';

/// The Wellness tab in Wellness focus: trends and history (W1) and a past
/// day (W2), docs/APP_FOCUS.md part 4.
void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
  });
  tearDown(() => db.close());

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));

  testWidgets('W1 with a month of watch nights and check-ins: the trends in '
      'their order; no dials, advice, check-in card or Energy', (tester) async {
    await wellnessFocus(db);
    await connectHealth(db);
    await watchNights(db);
    await answerToday(db);
    await checkInDaysAgo(db, 2);
    await pumpWellnessToday(tester, db);
    await openWellnessTab(tester);

    expect(find.byKey(const ValueKey('wellness_trends')), findsOneWidget);
    expect(find.byKey(const ValueKey('wellness_list')), findsNothing);
    expect(find.text('Trends and history'), findsOneWidget);
    expect(trendRows(tester), [
      'wellness_trend_readiness',
      'wellness_trend_sleep_score',
      'StrainTrendCard',
      'SleepTimingCard',
      'CheckInTrendCard',
      '_Biomarkers',
      'BodyTrendCard',
      '_Training',
      'BiologicalAgeCard',
      'PastDaysCard',
    ]);
    expect(find.byKey(const Key('wellness_dials')), findsNothing);
    expect(find.byKey(const Key('wellness_check_in')), findsNothing);
    expect(find.byKey(const Key('energy_card')), findsNothing);
    expect(
      find.textContaining('30-day average', findRichText: true),
      findsNWidgets(2),
    );

    // The Days list: seven of the past days, the rest behind Show all.
    final days = find.byKey(const Key('wellness_days'));
    await reveal(tester, days);
    expect(find.text('Show all 25'), findsOneWidget);
  });

  testWidgets('W1, the range: 7 days re-reads the average and the days', (
    tester,
  ) async {
    await wellnessFocus(db);
    await connectHealth(db);
    await watchNights(db);
    await pumpWellnessToday(tester, db);
    await openWellnessTab(tester);

    await tapOn(tester, find.text('7 days'));
    expect(
      find.textContaining('7-day average', findRichText: true),
      findsNWidgets(2),
    );
    await reveal(tester, find.byKey(const Key('wellness_days')));
    expect(find.byKey(const Key('wellness_days_all')), findsNothing);
  });

  testWidgets('W1, the first week on the check-in alone: one day draws no '
      'line yet, and there is no past day to list', (tester) async {
    await wellnessFocus(db);
    await checkInDaysAgo(db, 0);
    await pumpWellnessToday(tester, db);
    await openWellnessTab(tester);

    expect(trendRows(tester), [
      'wellness_trend_readiness',
      'wellness_trend_sleep_score',
      'StrainTrendCard',
      'SleepTimingCard',
      'CheckInTrendCard',
      // Time asleep, from the logged night.
      '_Biomarkers',
      'BodyTrendCard',
      '_Training',
      'BiologicalAgeCard',
    ]);
    expect(find.text('The line starts with a second day'), findsNWidgets(2));
    expect(
      find.descendant(
        of: find.byKey(const Key('wellness_trend_readiness')),
        matching: find.byType(MarkerChart),
      ),
      findsNothing,
    );
  });

  testWidgets('W1 without a birth year: the age card points to Profile, '
      'where Wellness focus keeps it', (tester) async {
    await wellnessFocus(db);
    await connectHealth(db);
    await watchNights(db);
    await pumpWellnessToday(tester, db);
    await openWellnessTab(tester);
    final card = find.byKey(const Key('biological_age_birth_year'));
    await reveal(tester, card);
    expect(
      tester.widget<Text>(card).data,
      'It needs your birth year. Add it in Profile, under Body.',
    );
  });

  testWidgets('W1 with no health source and no check-in: Body, and the '
      'load of the training log', (tester) async {
    await wellnessFocus(db, checkIn: false);
    await pumpWellnessToday(tester, db);
    await openWellnessTab(tester);

    expect(trendRows(tester), [
      'StrainTrendCard',
      'BodyTrendCard',
      '_Training',
    ]);
    expect(find.text('No weigh-in yet'), findsOneWidget);
  });

  testWidgets('W2: a past day without a check-in offers Add check-in; '
      'saving writes that day\'s record and recomputes its Readiness', (
    tester,
  ) async {
    await wellnessFocus(db);
    await connectHealth(db);
    await watchNights(db);
    await pumpWellnessToday(tester, db);
    await openWellnessTab(tester);
    final before = container(tester)
        .read(readinessHistoryProvider)
        .scoreOn(trendYesterday);
    expect(before, isNotNull);

    final row = find.byKey(Key('wellness_day_${trendYesterday.toIso()}'));
    await tapOn(tester, row);
    expect(find.byType(WellnessDayScreen), findsOneWidget);
    expect(find.text('A day from the history'), findsOneWidget);
    expect(find.byKey(const Key('wellness_day_dials')), findsOneWidget);
    expect(container(tester).read(wellnessShownDayProvider), trendYesterday);
    expect(find.text('Add check-in'), findsOneWidget);

    await tapOn(tester, find.byKey(const Key('check_in_open')));
    for (final key in ['ci_soreness_5', 'ci_rested_1', 'ci_stress_5']) {
      await tapOn(tester, find.byKey(ValueKey(key)));
    }
    await tapOn(tester, find.byKey(const Key('check_in_save')));

    final stored = await CheckInRepository(db).forDay(trendYesterday);
    expect(stored, isNotNull);
    expect((stored!.soreness, stored.rested, stored.stress), (5, 1, 5));
    // The day's answers, now shown with Change, and a lower Readiness.
    expect(find.byKey(const Key('check_in_change')), findsOneWidget);
    final after = container(tester)
        .read(readinessHistoryProvider)
        .scoreOn(trendYesterday);
    expect(after, lessThan(before!));

    // Back on the trends, the detail pages show today again.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      container(tester).read(wellnessShownDayProvider),
      container(tester).read(wellnessTodayProvider),
    );
  });

  testWidgets('W2 for a day with a check-in: its answers with Change, no '
      'Add check-in', (tester) async {
    await wellnessFocus(db);
    await connectHealth(db);
    await watchNights(db);
    await checkInDaysAgo(db, 1);
    await pumpWellnessToday(tester, db);
    await openWellnessTab(tester);

    await tapOn(
      tester,
      find.byKey(Key('wellness_day_${trendYesterday.toIso()}')),
    );
    expect(find.text('Add check-in'), findsNothing);
    expect(find.byKey(const Key('check_in_change')), findsOneWidget);
  });

  testWidgets('Workouts + Wellness keeps the dials tab', (tester) async {
    await wellnessOn(db, checkIn: true);
    await connectHealth(db);
    await watchNights(db);
    await pumpWellnessToday(tester, db);
    await openWellnessTab(tester);

    expect(find.byKey(const ValueKey('wellness_list')), findsOneWidget);
    expect(find.byKey(const ValueKey('wellness_trends')), findsNothing);
  });
}
