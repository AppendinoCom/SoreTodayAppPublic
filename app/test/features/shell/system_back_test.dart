import 'package:material_ui/material_ui.dart' show Key;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/features/workout/workout_screen.dart';

import '../../support/app_harness.dart';
import '../../support/test_database.dart';

/// Android's back button and back gesture: they go back a page, then to
/// the first tab, and only leave the app from there.
void main() {
  late AppDatabase db;
  late List<String> exits;

  setUp(() {
    db = testDatabase();
    exits = [];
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

  /// What the system sends when the lifter presses back.
  Future<void> pressBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  Finder tab(String label) => find.descendant(
    of: find.byType(FloatingTabBar),
    matching: find.text(label),
  );

  int selectedTab(WidgetTester tester) =>
      tester.widget<FloatingTabBar>(find.byType(FloatingTabBar)).selectedIndex;

  testWidgets('back on another tab goes to Today, not out of the app', (
    tester,
  ) async {
    await pumpApp(tester, db);
    await tester.tap(tab('Profile'));
    await tester.pumpAndSettle();
    expect(selectedTab(tester), 3);

    await pressBack(tester);
    expect(selectedTab(tester), 0);
    expect(exits, isEmpty);
  });

  testWidgets('back on Today leaves the app', (tester) async {
    await pumpApp(tester, db);
    await pressBack(tester);
    expect(exits, ['SystemNavigator.pop']);
  });

  testWidgets('back on a workout goes back to Today and keeps it', (
    tester,
  ) async {
    await pumpApp(tester, db);
    await tester.tap(find.byKey(const Key('today_start_empty')));
    await tester.pumpAndSettle();
    expect(find.byType(WorkoutScreen), findsOneWidget);

    await pressBack(tester);
    expect(find.byType(WorkoutScreen), findsNothing);
    expect(selectedTab(tester), 0);
    expect(exits, isEmpty);
  });
}
