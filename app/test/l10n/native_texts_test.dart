import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/l10n/build_native_texts.dart';
import '../../tool/l10n/native_texts.dart';
import '../../tool/l10n/swift_words.dart';

/// The texts of the watch, the lock screen, iOS and Android are generated
/// from the ARB files; Xcode has to know the ones of each language.
void main() {
  final arbs = readArbs(Directory('lib/l10n'));

  test('the native texts are in step with the ARB files', () {
    expect(
      [
        for (final MapEntry(key: path, value: content) in nativeFiles(
          arbs,
        ).entries)
          if (!File(path).existsSync() ||
              File(path).readAsStringSync() != content)
            path,
      ],
      isEmpty,
      reason: 'Run dart tool/l10n/build_native_texts.dart',
    );
  });

  test('the Xcode project knows every language', () {
    final project = File('ios/Runner.xcodeproj/project.pbxproj')
        .readAsStringSync();
    for (final region in arbs.keys.map(iosRegion)) {
      expect(
        RegExp(
          'path = "?${RegExp.escape(region)}'
          r'\.lproj/InfoPlist\.strings"?;',
        ).allMatches(project),
        hasLength(2),
        reason: '$region: run tool/l10n/add_to_xcode.rb',
      );
    }
    for (final file in ['Words.swift', 'WordsTexts.swift']) {
      expect(
        '/* $file in Sources */ = '.allMatches(project),
        hasLength(4),
        reason: file,
      );
    }
    expect(
      '/* Words.json in Resources */ = '.allMatches(project),
      hasLength(4),
    );
  });

  test('a Swift text has its English inside and a plural its forms', () {
    const english = {
      'waNextIs': 'Next: {name}',
      'waWhere': 'Where',
      'waSetCount': '{count, plural, =1{1 set} other{{count} sets}}',
      'warmup': 'Not a text of the watch',
    };
    final swift = swiftWords(english);
    expect(swift, contains('func nextIs(name: String)'));
    expect(swift, contains('var `where`: String'));
    expect(swift, contains('one: "1 set", other: "{count} sets"'));
    expect(swift, isNot(contains('Not a text')));

    final table = jsonDecode(
      swiftWordsTable({
        'en': english,
        'sk': {
          'waNextIs': 'Ďalej: {name}',
          'waWhere': 'Kde',
          'waSetCount':
              '{count, plural, one{1 séria} few{{count} série} '
              'other{# sérií}}',
        },
      }),
    );
    expect(table, {
      'sk': {
        'nextIs': 'Ďalej: {name}',
        'where': 'Kde',
        'setCount.one': '1 séria',
        'setCount.few': '{count} série',
        'setCount.other': '{count} sérií',
      },
    });
  });

  test('a plural text of the watch is one plural in every language', () {
    for (final MapEntry(key: code, value: arb) in arbs.entries) {
      for (final MapEntry(:key, :value) in arb.entries) {
        if (!key.startsWith(RegExp('wa[A-Z]'))) continue;
        if (!'$value'.contains(', plural,')) continue;
        expect(pluralForms('$value'), isNotNull, reason: '$code $key');
      }
    }
  });

  test('Android texts are escaped', () {
    expect(androidText('l\'app & "x" <b>'), r'''l\'app &amp; \"x\" &lt;b>''');
  });
}
