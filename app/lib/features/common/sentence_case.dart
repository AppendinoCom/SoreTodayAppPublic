import 'package:flutter/widgets.dart' show BuildContext;

import '../../l10n/generated/app_localizations.dart';

/// Upper and lower case as the app's language has them. The app's own
/// labels start with a capital; [inSentence] fits one into a sentence.
extension SentenceCase on AppLocalizations {
  /// [label] inside a sentence: lower case, except in German, whose nouns
  /// keep their capital.
  String inSentence(String label) => switch (localeName) {
    'de' => label,
    'tr' => label.replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase(),
    _ => label.toLowerCase(),
  };

  /// [text] as a sentence of its own: some languages begin it with a word
  /// that is written small elsewhere.
  String asSentence(String text) =>
      text.isEmpty ? text : upper(text[0]) + text.substring(1);

  /// [label] in capitals; Turkish has a dotted capital of its own.
  String upper(String label) => switch (localeName) {
    'tr' => label.replaceAll('i', 'İ').toUpperCase(),
    _ => label.toUpperCase(),
  };
}

/// A small heading set in capitals.
extension CapitalsText on String {
  String upperIn(BuildContext context) =>
      AppLocalizations.of(context).upper(this);
}
