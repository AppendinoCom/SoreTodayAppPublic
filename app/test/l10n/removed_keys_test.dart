import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The first generator screen's strings were left behind when Smart workout
/// replaced it. They stay out of the ARB, so the lifter never sees them.
void main() {
  const removed = [
    'genRir',
    'genStartSoon',
    'genTitle',
    'genRpeHint',
    'genFocus',
  ];

  test('the retired generator strings are not in the ARB', () {
    final arb = jsonDecode(
      File('lib/l10n/app_en.arb').readAsStringSync(),
    ) as Map<String, Object?>;
    for (final key in removed) {
      expect(arb.containsKey(key), isFalse, reason: key);
      expect(arb.containsKey('@$key'), isFalse, reason: key);
    }
  });
}
