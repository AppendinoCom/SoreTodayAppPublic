import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/settings/app_language.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

import '../../tool/l10n/build_native_texts.dart';
import '../support/icu_message.dart';

/// The plural forms a whole number can take (Unicode CLDR); the others
/// have one and other.
const _forms = {
  'cs': {'one', 'few', 'other'},
  'sk': {'one', 'few', 'other'},
  'pl': {'one', 'few', 'many', 'other'},
  'ru': {'one', 'few', 'many', 'other'},
  'ja': {'other'},
  'ko': {'other'},
  'zh': {'other'},
};

/// A complete language is one a lifter never falls back to English in.
void main() {
  final arbs = readArbs(Directory('lib/l10n'));
  final english = _texts(arbs['en']!);

  test('the app offers exactly the languages it has the texts of', () {
    final offered = {for (final l in AppLanguage.values) l.code};
    expect(arbs.keys.toSet(), offered);
    expect({
      for (final locale in AppLocalizations.supportedLocales)
        locale.toLanguageTag(),
    }, offered);
  });

  for (final MapEntry(key: code, value: arb) in arbs.entries) {
    if (code == 'en') continue;
    final texts = _texts(arb);

    test('$code has every text and none of its own', () {
      expect(english.keys.toSet().difference(texts.keys.toSet()), isEmpty);
      expect(texts.keys.toSet().difference(english.keys.toSet()), isEmpty);
      expect([
        for (final MapEntry(:key, :value) in texts.entries)
          if (value.trim().isEmpty && english[key]!.trim().isNotEmpty) key,
      ], isEmpty);
    });

    test('$code keeps the placeholders and has its plural forms', () {
      expect([
        for (final MapEntry(:key, :value) in texts.entries)
          if (english[key] case final original?)
            if (_fault(code, original, value) case final fault?) '$key: $fault',
      ], isEmpty);
    });
  }
}

Map<String, String> _texts(Map<String, Object?> arb) => {
  for (final MapEntry(:key, :value) in arb.entries)
    if (!key.startsWith('@')) key: value! as String,
};

/// What is wrong with [translation] of [english], or null.
String? _fault(String code, String english, String translation) {
  final IcuMessage original, shown;
  try {
    original = IcuMessage.parse(english);
    shown = IcuMessage.parse(translation);
  } on FormatException catch (error) {
    return error.message;
  }
  if (!_same(original.names, shown.names)) return 'other placeholders';
  if (!_same(
    {for (final (name, _) in original.plurals) name},
    {for (final (name, _) in shown.plurals) name},
  )) {
    return 'a plural is missing';
  }
  final needed = _forms[code] ?? const {'one', 'other'};
  for (final (name, forms) in shown.plurals) {
    if (!forms.containsAll(needed)) return 'plural forms of $name';
  }
  for (final (name, branches) in original.selects) {
    final isKept = shown.selects.any(
      (each) => each.$1 == name && _same(each.$2, branches),
    );
    if (!isKept) return 'choices of $name';
  }
  return null;
}

bool _same(Set<String> a, Set<String> b) =>
    a.length == b.length && a.containsAll(b);
