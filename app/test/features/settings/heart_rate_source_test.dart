import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/heart_rate/strap_link.dart';
import 'package:soretoday/domain/heart_rate/heart_rate_measurement.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/heart_rate/strap_provider.dart';

import '../../support/test_database.dart';
import 'settings_harness.dart';
import '../../support/under_bars.dart';

/// A strap in the test's hands: one found by the scan, which connects,
/// reports its battery and a beat.
class _FakeStrapLink implements StrapLink {
  final connects = <String>[];

  @override
  Stream<List<StrapFound>> scan({
    Duration time = const Duration(seconds: 15),
  }) => Stream.value([(id: 'h10', name: 'Polar H10', rssi: -55)]);

  @override
  Stream<StrapEvent> connect(String id) {
    connects.add(id);
    return Stream.fromIterable(const [
      StrapConnected(),
      StrapBattery(82),
      StrapBeat(HeartRateMeasurement(bpm: 141)),
    ]);
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await revealClear(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _key(String key) => find.byKey(ValueKey(key));

void main() {
  late AppDatabase db;
  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  testWidgets('a strap is found, paired, chosen and forgotten', (tester) async {
    final link = _FakeStrapLink();
    final h = SettingsHarness(
      tester,
      db,
      overrides: [strapLinkProvider.overrideWithValue(link)],
    );
    await h.pump();
    await h.tapRow('settings_heart_source');
    expect(
      find.text('Using Apple Watch; a strap paired here comes first'),
      findsOneWidget,
    );

    await _tap(tester, _key('strap_find'));
    await _tap(tester, find.text('Polar H10'));
    final stored = await h.storedSettings();
    expect(stored[AppPrefs.keyStrapId], 'h10');
    expect(stored[AppPrefs.keyStrapName], 'Polar H10');
    expect(link.connects, ['h10']);
    expect(find.text('Connected · 82 %'), findsOneWidget);
    expect(
      find.text('Using Polar H10; Apple Watch when the strap is off'),
      findsOneWidget,
    );

    await _tap(tester, _key('hr_source_strap'));
    expect((await h.storedSettings())[AppPrefs.keyHeartRateSource], 'strap');

    await _tap(tester, _key('strap_forget'));
    expect((await h.storedSettings())[AppPrefs.keyStrapId], isNull);
    expect(find.byKey(const Key('strap_paired')), findsNothing);
  });
}
