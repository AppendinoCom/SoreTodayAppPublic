import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/features/settings/account/account_controller.dart';

void main() {
  test('an unexpected sync error is logged by its kind, never with the row '
      'it quotes', () {
    // Made-up values: a JSON error quotes its source, a database error its
    // parameters.
    const source = '{"level":"lighter","band":"low","score":27}';
    final line = syncFailureLine(const FormatException('Unexpected', source));
    expect(line, 'Sync failed: FormatException');
    for (final leak in ['lighter', 'low', '27']) {
      expect(line, isNot(contains(leak)));
    }
  });
}
