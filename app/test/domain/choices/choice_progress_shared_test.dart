import 'package:flutter_test/flutter_test.dart';

import '../../support/shared_choices.dart';
import '../../support/shared_sheets.dart';

/// The cases the API reads too
/// (`api/src/testing/choice-progress.shared.test.ts`).
void main() {
  for (final json in casesOf(sharedFixture('choice-progress'))) {
    test(json['name']! as String, () {
      expect(sharedChoicesAnswer(json), json['expected']);
    });
  }
}
