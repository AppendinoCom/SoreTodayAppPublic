import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';

import '../../support/fake_health_store.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../../support/under_bars.dart';
import '../body_weight/body_harness.dart';
import '../wellness/readiness_harness.dart';
import 'wellness_today_harness.dart';

/// The Energy card's *By tonight* line: Wellness focus plans no training,
/// so it speaks of today's activity only (docs/APP_FOCUS.md 3.4); the
/// Workouts focus keeps the planned training in.
void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    // A plan for today exists; Wellness focus must not count it.
    await seedTraining(db);
    await watchNights(db);
  });
  tearDown(() => db.close());

  Future<void> openInfo(WidgetTester tester) async {
    await revealClear(tester, find.byKey(const Key('energy_info')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('energy_info')));
    await tester.pumpAndSettle();
  }

  testWidgets('Wellness focus: By tonight with today\'s activity so far, '
      'nothing planned', (tester) async {
    await wellnessFocus(db);
    await connectHealth(db);
    await pumpWellnessToday(tester, db);

    expect(
      find.textContaining("By tonight: with today's activity so far"),
      findsOneWidget,
    );
    expect(find.textContaining('planned'), findsNothing);

    await openInfo(tester);
    expect(
      find.textContaining("the Strain of today's activity so far"),
      findsOneWidget,
    );
    expect(find.textContaining('planned'), findsNothing);
  });

  testWidgets('Workouts focus: the planned training stays in', (tester) async {
    await wellnessOn(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await tester.tap(
      find.descendant(
        of: find.byType(FloatingTabBar),
        matching: find.text('Wellness'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('with the training done and any still planned'),
      findsOneWidget,
    );
    await openInfo(tester);
    expect(
      find.textContaining('what is still planned: Strain'),
      findsOneWidget,
    );
  });
}
