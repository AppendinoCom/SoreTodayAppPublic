import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A JSON decoder keeps the last of two equal keys without a word, so a
/// string added twice (often by two merged branches) could silently differ.
void main() {
  test('every ARB key is written once', () {
    final keys = RegExp(r'^  "([^"]+)":', multiLine: true)
        .allMatches(File('lib/l10n/app_en.arb').readAsStringSync())
        .map((match) => match.group(1)!);
    final seen = <String>{};
    final twice = [
      for (final key in keys)
        if (!seen.add(key)) key,
    ];
    expect(twice, isEmpty);
  });
}
