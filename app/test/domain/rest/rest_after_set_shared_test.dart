import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/rest/rest_rules.dart';
import 'package:soretoday/domain/workout_sheet.dart';

import '../../support/shared_sheets.dart';

/// The cases the web reads too (`fixtures/rest-after-set.json`).
void main() {
  final shared = sharedFixture('rest-after-set');
  final plan = sharedPlan(shared);

  group('what follows a logged set', () {
    for (final c in casesOf(shared)) {
      test(c['name']! as String, () {
        final sheets = buildWorkoutSheets(
          plan: plan,
          workout: sharedWorkout(c['rows']! as List<Object?>),
        );
        final [key, type, index] = c['after']! as List<Object?>;
        final sheet = sheets.firstWhere((s) => s.key == key);
        final decision = restAfterSet(
          sheets: sheets,
          sheet: sheet,
          line: sheet.lines.firstWhere(
            (l) => l.type.name == type && l.index == index,
          ),
          isFirstLog: c['first'] != false,
          timerEnabled: c['timer'] != false,
        );
        final rest = decision.rest;
        expect(
          rest == null
              ? null
              : {'seconds': rest.seconds, 'kind': rest.kind.name},
          c['rest'],
        );
        expect(decision.openNow, c['open']);
      });
    }
  });
}
