/// The languages the app is complete in. A language joins the list only
/// once `lib/l10n/app_XX.arb` holds every text (`test/l10n/` checks it).
enum AppLanguage {
  en('English'),
  de('Deutsch'),
  es('Español'),
  fr('Français'),
  it('Italiano'),
  pt('Português (Brasil)'),
  pl('Polski'),
  cs('Čeština'),
  sk('Slovenčina'),
  nl('Nederlands'),
  tr('Türkçe'),
  ru('Русский'),
  zh('简体中文'),
  ja('日本語'),
  ko('한국어'),
  hi('हिन्दी');

  const AppLanguage(this.ownName);

  /// The language's name in the language itself, as every list shows it.
  final String ownName;

  /// Its ISO 639-1 code, as the settings, the ARB files and the watch
  /// know it.
  String get code => name;

  static AppLanguage? ofCode(Object? code) {
    for (final language in values) {
      if (language.code == code) return language;
    }
    return null;
  }

  /// The first of [phoneLanguages] (language tags such as `de-AT`, in the
  /// order the phone prefers them) the app speaks, else English.
  static AppLanguage forPhone(Iterable<String> phoneLanguages) {
    for (final tag in phoneLanguages) {
      final parts = tag.replaceAll('_', '-').split('-');
      if (parts.first == 'zh' && parts.any(_traditional.contains)) continue;
      final language = ofCode(parts.first);
      if (language != null) return language;
    }
    return en;
  }

  /// Chinese written in traditional characters, which the app does not
  /// have: the lifter's next language, or English, is easier to read.
  static const _traditional = {'Hant', 'TW', 'HK', 'MO'};
}
