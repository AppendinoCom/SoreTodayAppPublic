import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/domain/cardio/cardio_prefs.dart';
import 'package:soretoday/features/settings/cardio_settings_row.dart';
import 'package:soretoday/l10n/generated/app_localizations_en.dart';

import '../../support/test_database.dart';
import 'settings_harness.dart';

/// The cardio settings are found on the Profile tab too: a Cardio row
/// under Training opens the Cardio page's sheet, and its line follows it.
void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  Finder rowLine(String text) => find.descendant(
    of: find.byKey(const Key('settings_cardio')),
    matching: find.text(text),
  );

  testWidgets('the Cardio row opens the sheet and shows what changed', (
    tester,
  ) async {
    final app = SettingsHarness(tester, db);
    await app.pump();
    await app.reveal(find.byKey(const Key('settings_cardio')));
    expect(rowLine('Cardio'), findsOneWidget);
    // Building muscle, nothing set: 40 minutes of sessions of their own.
    expect(rowLine('40 min a week · standalone'), findsOneWidget);

    await app.tapRow('settings_cardio');
    expect(find.text('Cardio settings'), findsOneWidget);
    expect(find.byKey(const ValueKey('cs_target')), findsOneWidget);
    // The block after lifting is off: only its switch shows.
    expect(find.byKey(const ValueKey('cs_after_minutes')), findsNothing);
    expect(find.byKey(const ValueKey('cs_standalone_minutes')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('cs_after_on')));
    await tester.tap(find.byKey(const ValueKey('cs_after_on')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('cs_after_minutes')), findsOneWidget);
    expect(find.byKey(const ValueKey('cs_after_activity')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('cs_standalone_on')));
    await tester.tap(find.byKey(const ValueKey('cs_standalone_on')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('cs_standalone_minutes')), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('cardio_settings_save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cardio_settings_save')));
    await tester.pumpAndSettle();

    expect(find.text('Cardio settings'), findsNothing);
    expect(rowLine('40 min a week · after lifting'), findsOneWidget);
  });

  testWidgets('turning both kinds off says no cardio is planned', (
    tester,
  ) async {
    final app = SettingsHarness(tester, db);
    await app.pump();
    await app.reveal(find.byKey(const Key('settings_cardio')));
    await app.tapRow('settings_cardio');
    await tester.ensureVisible(find.byKey(const ValueKey('cs_standalone_on')));
    await tester.tap(find.byKey(const ValueKey('cs_standalone_on')));
    await tester.pumpAndSettle();
    expect(find.text('No cardio planned for you'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('cardio_settings_save')));
    await tester.tap(find.byKey(const Key('cardio_settings_save')));
    await tester.pumpAndSettle();
    expect(rowLine('No cardio planned'), findsOneWidget);
  });

  test('the line says the target and the kinds of cardio', () {
    final l10n = AppLocalizationsEn();
    expect(
      cardioSettingsSubtitle(l10n, const CardioPrefs()),
      '90 min a week · standalone',
    );
    expect(
      cardioSettingsSubtitle(
        l10n,
        const CardioPrefs(
          weeklyMinutes: 60,
          afterLifting: CardioShape(on: true, minutes: 15),
          standalone: CardioShape(minutes: 30),
        ),
      ),
      '60 min a week · after lifting',
    );
    expect(
      cardioSettingsSubtitle(l10n, const CardioPrefs(weeklyMinutes: 0)),
      'No cardio planned',
    );
  });
}
