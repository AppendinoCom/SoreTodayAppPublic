import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/features/cardio/cardio.dart';
import 'package:soretoday/features/generate/generate_screen.dart';
import 'package:soretoday/features/history/history_log_view.dart';
import 'package:soretoday/features/history/insights/muscle_volume_screen.dart';
import 'package:soretoday/features/progress/progress_screen.dart';
import 'package:soretoday/features/settings/settings_screen.dart';

import '../../support/app_harness.dart';
import '../../support/test_database.dart';

/// The five tabs and the old places that moved into them.
void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  Finder tab(String label) => find.descendant(
    of: find.byType(FloatingTabBar),
    matching: find.text(label),
  );

  int selectedTab(WidgetTester tester) =>
      tester.widget<FloatingTabBar>(find.byType(FloatingTabBar)).selectedIndex;

  GoRouter router(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(FloatingTabBar)));

  testWidgets(
    'four tabs in order while Wellness is off, each with its header',
    (tester) async {
      await pumpApp(tester, db);
      final labels = tester
          .widget<FloatingTabBar>(find.byType(FloatingTabBar))
          .tabs
          .map((tab) => tab.label);
      expect(labels, ['Today', 'Workouts', 'Progress', 'Profile']);

      for (final (index, label) in labels.indexed) {
        await tester.tap(tab(label));
        await tester.pumpAndSettle();
        expect(selectedTab(tester), index);
        // The header and the tab's label: the title shows twice.
        expect(find.text(label).hitTestable(), findsNWidgets(2));
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Workouts: quick starts, then the program, routines and plans '
      'to start from', (tester) async {
    await pumpApp(tester, db);
    await tester.tap(tab('Workouts'));
    await tester.pumpAndSettle();
    for (final section in ['Program', 'My routines', 'Start from a plan']) {
      expect(find.text(section), findsOneWidget);
    }
    // No switch between parts any more; the history lives elsewhere.
    expect(find.text('History'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('quick_smart')));
    await tester.pumpAndSettle();
    expect(find.byType(GenerateScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('quick_cardio')));
    await tester.pumpAndSettle();
    expect(find.byType(CardioScreen), findsOneWidget);
  });

  testWidgets('old links lead to where their screens moved', (tester) async {
    await pumpApp(tester, db);
    router(tester).go('/history');
    await tester.pumpAndSettle();
    expect(selectedTab(tester), 2);
    expect(find.byType(HistoryEmpty), findsOneWidget);

    router(tester).go('/history/muscles');
    await tester.pumpAndSettle();
    expect(find.byType(MuscleVolumeScreen), findsOneWidget);
    expect(selectedTab(tester), 2);

    router(tester).go('/progress');
    await tester.pumpAndSettle();
    expect(find.byType(ProgressScreen), findsOneWidget);

    router(tester).go('/profile');
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(selectedTab(tester), 3);
  });

  testWidgets('Progress before any workout keeps the body area and says '
      'what will show', (tester) async {
    await pumpApp(tester, db);
    await tester.tap(tab('Progress'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('progress_first_run')), findsOneWidget);
    expect(find.text('Your progress shows here'), findsOneWidget);
    expect(find.byKey(const Key('progress_group_body')), findsOneWidget);
    expect(find.text('No weigh-ins yet'), findsOneWidget);
    expect(find.byKey(const Key('progress_summary')), findsNothing);
    expect(find.byKey(const ValueKey('progress_empty_start')), findsOneWidget);
  });
}
