import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';
import 'package:soretoday/features/wellness/wellness.dart';
import 'package:soretoday/features/wellness/wellness_providers.dart';

import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../wellness/readiness_harness.dart';
import '../wellness/wellness_trends_harness.dart';
import 'wellness_today_harness.dart';

/// Where Today's cards lead in Wellness focus once the Wellness tab is
/// the trends (docs/APP_FOCUS.md 3.1, part 4).
void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
    await wellnessFocus(db);
    await connectHealth(db);
    await watchNights(db);
  });
  tearDown(() => db.close());

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));

  Future<void> backToToday(WidgetTester tester) => tapOn(
    tester,
    find.descendant(
      of: find.byType(FloatingTabBar),
      matching: find.text('Today'),
    ),
  );

  testWidgets('This week opens the trends on 7 days', (tester) async {
    await pumpWellnessToday(tester, db);
    await tapOn(tester, find.byKey(const Key('wellness_week')));

    expect(find.byKey(const ValueKey('wellness_trends')), findsOneWidget);
    expect(
      find.textContaining('7-day average', findRichText: true),
      findsNWidgets(2),
    );
  });

  testWidgets('Tonight opens today\'s Sleep page, even after a past day '
      'was open on the Wellness tab', (tester) async {
    await pumpWellnessToday(tester, db);
    await openWellnessTab(tester);
    await tapOn(
      tester,
      find.byKey(Key('wellness_day_${trendYesterday.toIso()}')),
    );
    expect(container(tester).read(wellnessShownDayProvider), trendYesterday);

    await backToToday(tester);
    await tapOn(tester, find.byKey(const Key('wellness_tonight')));
    expect(find.byType(SleepScreen), findsOneWidget);
    expect(container(tester).read(wellnessShownDayProvider), readinessToday);
  });

  testWidgets('the hero opens today\'s Readiness page, the one the trends '
      'open', (tester) async {
    await pumpWellnessToday(tester, db);
    await tapOn(tester, find.byKey(const Key('wellness_day_hero')));
    expect(find.byType(ReadinessScreen), findsOneWidget);
    expect(container(tester).read(wellnessShownDayProvider), readinessToday);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('wellness_trends')), findsOneWidget);
  });
}
