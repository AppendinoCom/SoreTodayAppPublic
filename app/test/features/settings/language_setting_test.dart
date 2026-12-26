import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/language_providers.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

import '../../support/app_harness.dart';
import '../../support/test_database.dart';
import 'settings_harness.dart' show SettingsHarness;

final _german = lookupAppLocalizations(const Locale('de'));

void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  Finder key(String value) => find.byKey(ValueKey(value));

  testWidgets('Appearance changes the language at once, and back', (
    tester,
  ) async {
    final profile = SettingsHarness(tester, db);
    await profile.pump();
    await profile.tapRow('settings_language');
    expect(find.text('Same as phone'), findsWidgets);

    await tester.tap(key('language_Deutsch'));
    await tester.pumpAndSettle();
    expect(find.text(_german.settingsLanguage), findsOneWidget);
    expect((await profile.storedSettings())[AppPrefs.keyLanguage], 'de');

    await tester.tap(key('language_${_german.settingsLanguagePhone}'));
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);
    expect((await profile.storedSettings())[AppPrefs.keyLanguage], isNull);
  });

  testWidgets("the first start opens in the phone's language", (tester) async {
    await pumpApp(
      tester,
      db,
      firstStart: true,
      overrides: [
        phoneLanguagesProvider.overrideWithValue(const ['de-AT', 'en-US']),
      ],
    );
    expect(find.text(_german.obLanguageTitle), findsOneWidget);

    // Another one shows the question in it, and stays there.
    await tester.tap(key('language_English'));
    await tester.pumpAndSettle();
    expect(find.text('Which language do you want?'), findsOneWidget);

    await tester.tap(key('ob_language_continue'));
    await tester.pumpAndSettle();
    expect(key('ob_begin'), findsOneWidget);
  });
}
