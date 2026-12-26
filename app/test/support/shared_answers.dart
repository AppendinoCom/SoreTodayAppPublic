import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'shared_sheets.dart';

/// Checks what [answer] says of every case under [key] of
/// `fixtures/<file>.json` against its `expected`: the app is the
/// reference. With `WRITE_SHARED_CASES` set, answers that changed are
/// written into the file instead.
void testSharedCases(
  String file,
  Map<String, Object?> shared,
  Object? Function(Map<String, Object?> json) answer, {
  String key = 'cases',
}) {
  final isWriting = Platform.environment.containsKey('WRITE_SHARED_CASES');
  var isChanged = false;
  for (final json in casesOf(shared, key)) {
    test(json['name']! as String, () {
      final actual = jsonDecode(jsonEncode(answer(json)));
      if (!isWriting) {
        expect(actual, json['expected']);
      } else if (!equals(json['expected']).matches(actual, {})) {
        json['expected'] = actual;
        isChanged = true;
      }
    });
  }
  tearDownAll(() {
    if (!isChanged) return;
    File('../fixtures/$file.json').writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(shared)}\n',
    );
  });
}
