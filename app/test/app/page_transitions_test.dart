import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/app.dart';
import 'package:soretoday/app/router.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/app/theme/page_transitions.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/features/cardio/cardio_progress_screen.dart';
import 'package:soretoday/features/history/insights/activity_screen.dart';
import 'package:soretoday/features/workout/workout_screen.dart';

import '../support/app_harness.dart';
import '../support/test_database.dart';

/// go_router builds real Material pages only when it finds the same
/// `MaterialApp` class it was built against (`package:material_ui`). With
/// another one it quietly falls back to pages without a transition, which
/// on iOS also means no back swipe. These tests pin the real pages down.
void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  GoRouter router(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(SoreTodayApp)))
          .read(routerProvider);

  PageRoute<dynamic> routeOf(WidgetTester tester, Finder page) =>
      ModalRoute.of(tester.element(page))! as PageRoute<dynamic>;

  /// A swipe from the left edge of the screen to past its middle.
  Future<void> edgeSwipe(WidgetTester tester) async {
    await tester.dragFrom(const Offset(4, 500), const Offset(320, 0));
    await tester.pumpAndSettle();
  }

  void expectRealPage(PageRoute<dynamic> route) {
    expect(route.settings, isA<MaterialPage<dynamic>>());
    expect(route.settings, isNot(isA<NoTransitionPage<dynamic>>()));
    expect(route, isA<MaterialRouteTransitionMixin<dynamic>>());
    expect(route.transitionDuration, greaterThan(Duration.zero));
  }

  /// The scaffolds are see-through; while pages slide past each other each
  /// one must bring the background along, or the page below shows through.
  void expectOpaque(WidgetTester tester, Finder page) {
    final background = find
        .ancestor(of: page, matching: find.byType(AppBackground))
        .first;
    expect(ModalRoute.of(tester.element(background)), routeOf(tester, page));
  }

  testWidgets('a page on the root navigator slides in and swipes back', (
    tester,
  ) async {
    await pumpApp(tester, db);
    router(tester).push(cardioProgressRoute);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // Half way through the push the page is still moving in.
    final page = find.byType(CardioProgressScreen);
    expect(page, findsOneWidget);
    expect(routeOf(tester, page).animation!.value, inExclusiveRange(0, 1));
    await tester.pumpAndSettle();

    final route = routeOf(tester, page);
    expectRealPage(route);
    expectOpaque(tester, page);
    expect(route.popGestureEnabled, isTrue);

    await edgeSwipe(tester);
    expect(page, findsNothing);
    expect(router(tester).state.uri.path, todayRoute);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets(
    'a page inside a tab swipes back to the tab, past the shell PopScope',
    (tester) async {
      await pumpApp(tester, db);
      router(tester).go(progressRoute);
      await tester.pumpAndSettle();
      router(tester).push('$progressRoute/activity');
      await tester.pumpAndSettle();

      final page = find.byType(ActivityScreen);
      final route = routeOf(tester, page);
      expectRealPage(route);
      expectOpaque(tester, page);
      // The shell holds Android's back on any tab but Today; that must not
      // reach the pages pushed inside the tab.
      expect(route.popGestureEnabled, isTrue);

      await edgeSwipe(tester);
      expect(page, findsNothing);
      expect(router(tester).state.uri.path, progressRoute);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('a page pushed with Navigator swipes back too', (tester) async {
    await pumpApp(tester, db);
    final navigator = Navigator.of(
      tester.element(find.text('Today').first),
      rootNavigator: true,
    );
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('pushed')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('pushed'), findsOneWidget);

    await edgeSwipe(tester);
    expect(find.text('pushed'), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('Android gets the Material page transition, not a jump cut', (
    tester,
  ) async {
    await pumpApp(tester, db);
    router(tester).push(cardioProgressRoute);
    await tester.pumpAndSettle();
    final page = find.byType(CardioProgressScreen);
    expectRealPage(routeOf(tester, page));
    expectOpaque(tester, page);
    final builder = Theme.of(tester.element(page))
        .pageTransitionsTheme
        .builders[TargetPlatform.android];
    expect(
      builder,
      isA<OpaquePageTransitionsBuilder>().having(
        (opaque) => opaque.platform,
        'platform',
        isA<PredictiveBackPageTransitionsBuilder>(),
      ),
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('a live workout keeps its leave prompt for the swipe', (
    tester,
  ) async {
    await seedFixture(db);
    await pumpApp(tester, db);
    router(tester).push('/workout/p-c2-w2-d1');
    await tester.pumpAndSettle();

    final page = find.byType(WorkoutScreen);
    final route = routeOf(tester, page);
    expectRealPage(route);
    expectOpaque(tester, page);
    // The open workout holds the pop, so the system swipe stands down and
    // the screen's own edge swipe asks instead.
    expect(route.popGestureEnabled, isFalse);

    await tester.flingFrom(const Offset(8, 500), const Offset(300, 0), 1500);
    await tester.pumpAndSettle();
    expect(find.text('Leave this workout?'), findsOneWidget);
    expect(page, findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
