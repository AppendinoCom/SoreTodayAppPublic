import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/notification_permission.dart';

import '../../support/fake_notification_permission.dart';
import '../../support/test_database.dart';
import 'settings_harness.dart';

const _note = 'Allow notifications';

void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  Future<SettingsHarness> open(
    WidgetTester tester,
    FakeNotificationPermission permission,
  ) async {
    final harness = SettingsHarness(
      tester,
      db,
      overrides: [notificationPermissionProvider.overrideWithValue(permission)],
    );
    await harness.pump();
    await harness.reveal(find.text('Lower other audio'));
    return harness;
  }

  testWidgets('with notifications allowed there is nothing to say', (
    tester,
  ) async {
    await open(tester, FakeNotificationPermission());
    expect(find.text(_note), findsNothing);
  });

  testWidgets('without them the timer sound says the locked end is silent, '
      'and a tap asks the system', (tester) async {
    final permission = FakeNotificationPermission(granted: false);
    final harness = await open(tester, permission);
    expect(find.text(_note), findsOneWidget);
    expect(find.textContaining('makes no sound'), findsOneWidget);

    await harness.tap(find.text(_note));
    expect(permission.requests, 1);
    expect(find.text(_note), findsNothing);
  });

  testWidgets('allowed in the system settings, it goes once the app is back', (
    tester,
  ) async {
    final permission = FakeNotificationPermission(granted: false);
    await open(tester, permission);
    expect(find.text(_note), findsOneWidget);

    permission.granted = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text(_note), findsNothing);
  });

  testWidgets('with the sound off there is no sound to miss', (tester) async {
    final permission = FakeNotificationPermission(granted: false);
    final harness = await open(tester, permission);
    await harness.reveal(find.text('Off'));
    await harness.tap(find.text('Off'));
    expect(find.text(_note), findsNothing);
  });
}
