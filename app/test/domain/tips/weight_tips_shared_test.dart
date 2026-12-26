import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../support/shared_sheets.dart';
import '../../support/shared_tips.dart';

/// The cases the API reads too
/// (`api/src/testing/weight-tips.shared.test.ts`): the app is the
/// reference. With `WRITE_SHARED_CASES` set the expected side of a file
/// whose answers changed is written anew instead.
void main() {
  final isWriting = Platform.environment.containsKey('WRITE_SHARED_CASES');
  for (final file in const [
    'weight-tips',
    'progression-rules',
    'weight-tips-mixed',
    'percent-tips',
  ]) {
    group(file, () {
      final shared = sharedFixture(file);
      var isChanged = false;
      for (final json in casesOf(shared)) {
        test(json['name']! as String, () {
          final actual = jsonDecode(jsonEncode(sharedTipsAnswer(json)));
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
    });
  }
}
