import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/settings/settings_screen.dart';
import 'package:soretoday/features/settings/wellness/wellness_settings_page.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';
import 'package:soretoday/features/today/today_screen.dart';

import '../../support/app_harness.dart';
import '../../support/test_database.dart';

/// The shell in Wellness focus (docs/APP_FOCUS.md 1.1): three tabs, back
/// and a tap on the current tab as with five, and links into the hidden
/// workout surfaces open Today.
void main() {
  late AppDatabase db;
  late List<String> exits;

  setUp(() async {
    db = testDatabase();
    exits = [];
    // Wellness focus with the stored Wellness switch off: the focus alone
    // turns Wellness on.
    await SettingsRepository(db).put(AppFocus.key, AppFocus.wellness.name);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'SystemNavigator.pop') exits.add(call.method);
          return null;
        });
  });
  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
    await db.close();
  });

  FloatingTabBar bar(WidgetTester tester) =>
      tester.widget<FloatingTabBar>(find.byType(FloatingTabBar));

  Finder tab(String label) => find.descendant(
    of: find.byType(FloatingTabBar),
    matching: find.text(label),
  );

  GoRouter router(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(FloatingTabBar)));

  testWidgets('exactly Today, Wellness and Profile', (tester) async {
    await pumpApp(tester, db);
    expect(bar(tester).tabs.map((t) => t.label), [
      'Today',
      'Wellness',
      'Profile',
    ]);
    for (final (index, label) in ['Today', 'Wellness', 'Profile'].indexed) {
      await tester.tap(tab(label));
      await tester.pumpAndSettle();
      expect(bar(tester).selectedIndex, index);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('back goes to Today first, then leaves the app', (tester) async {
    await pumpApp(tester, db);
    await tester.tap(tab('Profile'));
    await tester.pumpAndSettle();
    expect(bar(tester).selectedIndex, 2);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(bar(tester).selectedIndex, 0);
    expect(exits, isEmpty);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(exits, hasLength(1));
  });

  testWidgets('tapping the current tab goes back to its first page', (
    tester,
  ) async {
    await pumpApp(tester, db);
    await tester.tap(tab('Profile'));
    await tester.pumpAndSettle();
    router(tester).go(wellnessSettingsRoute);
    await tester.pumpAndSettle();
    expect(find.byType(WellnessSettingsPage), findsOneWidget);

    await tester.tap(tab('Profile'));
    await tester.pumpAndSettle();
    expect(find.byType(WellnessSettingsPage), findsNothing);
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('links into hidden surfaces open Today', (tester) async {
    await pumpApp(tester, db);
    await tester.tap(tab('Profile'));
    await tester.pumpAndSettle();
    for (final path in [
      workoutsRoute,
      progressRoute,
      historyRoute,
      '/history',
      gymsRoute,
      exercisesRoute,
    ]) {
      router(tester).go(path);
      await tester.pumpAndSettle();
      expect(bar(tester).selectedIndex, 0, reason: path);
      expect(find.byType(TodayScreen), findsOneWidget, reason: path);
      await tester.tap(tab('Profile'));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('the Wellness tab opens, which Workouts focus would send to '
      'Today with the switch off', (tester) async {
    await pumpApp(tester, db);
    router(tester).go(wellnessRoute);
    await tester.pumpAndSettle();
    expect(bar(tester).selectedIndex, 1);
  });
}
