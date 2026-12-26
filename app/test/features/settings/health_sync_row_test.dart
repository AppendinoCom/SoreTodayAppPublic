import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/health/health_log.dart';
import 'package:soretoday/domain/health/health_store.dart';
import 'package:soretoday/features/settings/settings_widgets.dart';

import '../../support/fake_health_store.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../body_weight/body_harness.dart';
import '../../support/under_bars.dart';

Future<void> _openHealth(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(FloatingTabBar),
      matching: find.text('Profile'),
    ),
  );
  await tester.pumpAndSettle();
  // The health store row lives on Profile → Wellness.
  await scrollClear(
    tester,
    find.byKey(const Key('settings_wellness')),
    300,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.tap(find.byKey(const Key('settings_wellness')));
  await tester.pumpAndSettle();
  await scrollClear(
    tester,
    find.byKey(const Key('settings_health')),
    300,
    scrollable: find.descendant(
      of: find.byKey(const Key('wellness_settings')),
      matching: find.byType(Scrollable),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
  });
  tearDown(() => db.close());

  SwitchTile healthSwitch(WidgetTester tester) =>
      tester.widget<SwitchTile>(find.byKey(const Key('settings_health')));

  testWidgets('off at first; on asks for access and syncs', (tester) async {
    final store = FakeHealthStore();
    await pumpBodyApp(tester, db, health: store);
    await _openHealth(tester);
    expect(healthSwitch(tester).value, isFalse);
    expect(store.accessAsks, 0);

    await tester.tap(find.byKey(const Key('settings_health')));
    await tester.pumpAndSettle();
    expect(store.accessAsks, 1);
    expect(healthSwitch(tester).value, isTrue);
    expect(
      (await HealthLog(db).enabledSince())!.isAtSameMomentAs(trainingNow),
      isTrue,
    );

    await tester.tap(find.byKey(const Key('settings_health')));
    await tester.pumpAndSettle();
    expect(healthSwitch(tester).value, isFalse);
    expect(await HealthLog(db).enabledSince(), isNull);
  });

  testWidgets('access refused: the switch stays off and says why', (
    tester,
  ) async {
    await pumpBodyApp(tester, db, health: FakeHealthStore(grant: false));
    await _openHealth(tester);
    await tester.tap(find.byKey(const Key('settings_health')));
    await tester.pumpAndSettle();
    expect(healthSwitch(tester).value, isFalse);
    expect(find.textContaining('No access was granted'), findsOneWidget);
  });

  testWidgets('without a health store the switch does nothing', (tester) async {
    final store = FakeHealthStore(state: HealthAvailability.unavailable);
    await pumpBodyApp(tester, db, health: store, dark: true);
    await _openHealth(tester);
    expect(find.text('Not available on this device.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('settings_health')));
    await tester.pumpAndSettle();
    expect(store.accessAsks, 0);
    expect(healthSwitch(tester).value, isFalse);
  });
}
