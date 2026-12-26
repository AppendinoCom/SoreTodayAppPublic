import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';
import 'package:soretoday/data/account/plan_manager_providers.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/features/coaching/coach_mode_tile.dart';

import '../../support/test_database.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  // Bug 2026-12-21: the switch read the setting once, so one a sync
  // brought later (turned on on the web) showed as off.
  test('the switch follows a setting a sync brings', () async {
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    final sub = container.listen(coachModeSettingProvider, (_, _) {});
    addTearDown(sub.close);
    expect(await container.read(coachModeSettingProvider.future), isFalse);

    await SettingsRepository(db).put(coachModeKey, true);
    container.read(dataEpochProvider.notifier).bump();
    expect(await container.read(coachModeSettingProvider.future), isTrue);
  });

  Future<void> pumpTile(WidgetTester tester) => tester.pumpWidget(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(body: CoachClientsTile()),
      ),
    ),
  );

  testWidgets('the Clients row shows only while coaching is on', (
    tester,
  ) async {
    await pumpTile(tester);
    await tester.pumpAndSettle();
    expect(find.text('Clients'), findsNothing);

    await tester.runAsync(() => SettingsRepository(db).put(coachModeKey, true));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(CoachClientsTile)),
    );
    container.read(dataEpochProvider.notifier).bump();
    await tester.pumpAndSettle();
    expect(find.text('Clients'), findsOneWidget);
    expect(find.text('No clients yet'), findsOneWidget);
  });
}
