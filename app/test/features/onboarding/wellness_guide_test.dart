import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/health/health_providers.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/onboarding/onboarding_profile.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

import '../../support/app_harness.dart';
import '../../support/fake_health_store.dart';
import '../../support/free_app.dart';
import '../../support/test_database.dart';

Finder _key(String value) => find.byKey(ValueKey(value));

Future<void> _tap(WidgetTester tester, Finder finder) => tapOn(tester, finder);

void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  Future<WellnessPrefs> stored() async =>
      AppPrefs.fromMap(await SettingsRepository(db).all()).wellness;

  testWidgets('an install from before Wellness: the New card opens the '
      'guide once, and the close puts it away', (tester) async {
    await SettingsRepository(db).put(OnboardingProfile.keyCompleted, true);
    await pumpApp(
      tester,
      db,
      overrides: [healthStoreProvider.overrideWithValue(FakeHealthStore())],
    );
    expect(_key('today_new_wellness'), findsOneWidget);
    expect(find.text('New: Wellness'), findsOneWidget);

    await _tap(tester, _key('new_wellness_set_up'));
    expect(find.text('Train by how you recovered'), findsOneWidget);
    await _tap(tester, _key('wg_not_now'));
    expect((await stored()).guideSeen, isTrue);
    expect(_key('today_new_wellness'), findsNothing);
  });

  testWidgets('the close on the New card puts it away for good', (
    tester,
  ) async {
    await SettingsRepository(db).put(OnboardingProfile.keyCompleted, true);
    await pumpApp(
      tester,
      db,
      overrides: [healthStoreProvider.overrideWithValue(FakeHealthStore())],
    );
    await _tap(tester, _key('new_wellness_close'));
    expect(_key('today_new_wellness'), findsNothing);
    final prefs = await stored();
    expect(prefs.guideSeen, isTrue);
    expect(prefs.enabled, isFalse);
  });

  testWidgets('a new install never sees the New card', (tester) async {
    await pumpApp(
      tester,
      db,
      overrides: [healthStoreProvider.overrideWithValue(FakeHealthStore())],
    );
    expect(_key('today_new_wellness'), findsNothing);
  });
}
