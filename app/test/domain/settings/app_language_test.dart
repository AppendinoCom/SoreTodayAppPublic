import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/sync/sync_scope.dart';

void main() {
  test("the phone's first language the app speaks, else English", () {
    AppLanguage of(List<String> tags) => AppLanguage.forPhone(tags);
    expect(of(['de-AT', 'en-US']), AppLanguage.de);
    expect(of(['da-DK', 'pt-PT']), AppLanguage.pt);
    expect(of(['en-GB', 'de']), AppLanguage.en);
    expect(of(['da']), AppLanguage.en);
    expect(of([]), AppLanguage.en);
  });

  test('traditional Chinese goes on to the next language', () {
    for (final tag in ['zh-Hant-TW', 'zh_TW', 'zh-HK']) {
      expect(AppLanguage.forPhone([tag, 'de']), AppLanguage.de, reason: tag);
    }
  });

  test('the choice is stored by code and follows the phone without one', () {
    expect(const AppPrefs().language, isNull);
    final chosen = AppPrefs.fromMap({AppPrefs.keyLanguage: 'de'});
    expect(chosen.language, AppLanguage.de);
    expect(AppPrefs.fromMap({AppPrefs.keyLanguage: 'xx'}).language, isNull);
    // Left behind by a build of before: not a choice made here.
    expect(AppPrefs.fromMap({'locale': 'de'}).language, isNull);
  });

  test('the language stays on the device, as the theme does', () {
    expect(deviceOnlySettings, contains(AppPrefs.keyLanguage));
  });

  test('every language goes by a name of its own', () {
    final names = {for (final l in AppLanguage.values) l.ownName};
    expect(names, hasLength(AppLanguage.values.length));
  });
}
