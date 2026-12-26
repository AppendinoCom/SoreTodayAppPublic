import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/coaching/coach_clients_providers.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';

import '../../support/app_harness.dart';
import '../../support/coach_fixtures.dart';
import '../../support/test_database.dart';

void main() {
  late AppDatabase db;
  late FakeCoachClientsApi api;
  setUp(() {
    db = testDatabase();
    api = FakeCoachClientsApi();
  });
  tearDown(() => db.close());

  Future<GoRouter> open(WidgetTester tester, String route) async {
    await pumpApp(
      tester,
      db,
      overrides: [coachClientsApiProvider.overrideWithValue(api)],
    );
    final router = GoRouter.of(tester.element(find.byType(FloatingTabBar)));
    router.push(route);
    await tester.pumpAndSettle();
    return router;
  }

  /// Scrolls the page [page] (its list's key) until [target] shows.
  Future<void> scrollTo(WidgetTester tester, String page, Finder target) async {
    await tester.scrollUntilVisible(
      target,
      200,
      scrollable: find.descendant(
        of: find.byKey(ValueKey(page)),
        matching: find.byType(Scrollable),
      ),
    );
    // Built ahead of the screen is not on it yet.
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
  }

  testWidgets('lists the clients with their week and the feed', (tester) async {
    await open(tester, coachClientsRoute);
    expect(find.text('Sam Client'), findsOneWidget);
    expect(find.text('Strength Block · week 3 of 4'), findsOneWidget);
    expect(find.text('Ends soon'), findsOneWidget);
    expect(find.text('1 of 3 done this week'), findsOneWidget);
    expect(find.text('Riley Client'), findsOneWidget);
    expect(find.text('No program running'), findsOneWidget);
    expect(find.text('No workout yet'), findsOneWidget);
    await scrollTo(
      tester,
      'coach_clients_page',
      find.text('Sam Client missed Hinge & Pull'),
    );
    expect(find.text('Sam Client finished Squat & Press'), findsOneWidget);
  });

  testWidgets('a client shows the week with notes and private notes', (
    tester,
  ) async {
    await open(tester, coachClientsRoute);
    await tester.tap(find.byKey(const ValueKey('coach_client_$samId')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('client_detail_page')), findsOneWidget);
    expect(find.text('Hinge & Pull · Missed'), findsOneWidget);
    expect(find.text('Keep every set at RIR 2.'), findsOneWidget);
    expect(find.text('Read'), findsOneWidget);
    await scrollTo(tester, 'client_detail_page', find.text('Not read yet'));
    await scrollTo(
      tester,
      'client_detail_page',
      find.text('Left knee: check deep squats.'),
    );
    expect(find.text('Only you see these.'), findsOneWidget);
  });

  testWidgets('the coach writes a note for a day of the client', (
    tester,
  ) async {
    await open(tester, coachClientRoute(samId));
    final add = find.byKey(const ValueKey('client_add_note_2026-12-05'));
    await scrollTo(tester, 'client_detail_page', add);
    await tester.tap(add);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Walk 30 minutes');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('coach_note_save')));
    await tester.pumpAndSettle();
    expect(api.writes, ['day $samId 2026-12-05 Walk 30 minutes']);
  });

  testWidgets('the coach deletes a note of a day', (tester) async {
    await open(tester, coachClientRoute(samId));
    final note = find.byKey(const ValueKey('client_note_n-fri'));
    await scrollTo(tester, 'client_detail_page', note);
    await tester.tap(note);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('coach_note_delete')));
    await tester.pumpAndSettle();
    expect(api.writes, ['delete day $samId n-fri']);
  });

  testWidgets('without a connection it says so and keeps what it had', (
    tester,
  ) async {
    final router = await open(tester, coachClientsRoute);
    api.offline = true;
    router.pop();
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(FloatingTabBar)))
        .push(coachClientsRoute);
    await tester.pumpAndSettle();
    expect(
      find.text('Needs a connection. Showing what was loaded last.'),
      findsOneWidget,
    );
    expect(find.text('Sam Client'), findsOneWidget);
  });

  testWidgets('without a connection and nothing loaded it says only that', (
    tester,
  ) async {
    api.offline = true;
    await open(tester, coachClientsRoute);
    expect(
      find.text(
        "Needs a connection. Your clients load from your account's server.",
      ),
      findsOneWidget,
    );
    expect(find.text('Sam Client'), findsNothing);
  });

  testWidgets('while the server does not answer it shows what it had, '
      'without edits', (tester) async {
    final router = await open(tester, coachClientRoute(samId));
    router.pop();
    await tester.pumpAndSettle();
    api.hold = Completer<void>();
    GoRouter.of(tester.element(find.byType(FloatingTabBar)))
        .push(coachClientRoute(samId));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const ValueKey('coach_refreshing')), findsOneWidget);
    expect(find.text('This week'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Add note'), findsNothing);

    api.hold!.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('coach_refreshing')), findsNothing);
    expect(find.text('Add note'), findsWidgets);
  });
}
