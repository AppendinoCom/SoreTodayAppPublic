import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/wellness/baseline.dart';
import 'package:soretoday/domain/wellness/readiness_confidence.dart';

import 'readiness_plan_fixtures.dart';

/// How sure the score is (READINESS_PLAN.md §11.7).
void main() {
  test('no Readiness: no score', () {
    expect(readinessConfidenceOf(null), ReadinessConfidence.noScore);
  });

  group('check-in only', () {
    test('the Body part alone', () {
      expect(
        readinessConfidenceOf(moderateDay),
        ReadinessConfidence.checkInOnly,
      );
    });

    test('the Body part and a logged night', () {
      expect(
        readinessConfidenceOf(fromCheckIn(rested: 3, sleep: 70)),
        ReadinessConfidence.checkInOnly,
      );
    });
  });

  group('learning', () {
    test('a heart part whose normal is being learned', () {
      expect(
        readinessConfidenceOf(
          fromWatch(state: BaselineState.learning, sleep: 70),
        ),
        ReadinessConfidence.learning,
      );
    });

    test('heart rate and the check-in, without Sleep, is learning', () {
      final r = fromWatch(
        hrv: false,
        checkIn: planCheckIn(rested: 3, soreness: 3, stress: 3),
      );
      expect(readinessConfidenceOf(r), ReadinessConfidence.learning);
    });
  });

  group('full', () {
    test('a learned normal with HRV', () {
      expect(readinessConfidenceOf(fromWatch()), ReadinessConfidence.full);
    });

    test('a learned heart rate with Sleep', () {
      expect(
        readinessConfidenceOf(fromWatch(hrv: false, sleep: 70)),
        ReadinessConfidence.full,
      );
    });

    test('the check-in beside the watch keeps it full', () {
      final r = fromWatch(
        sleep: 70,
        checkIn: planCheckIn(rested: 3, soreness: 3, stress: 3),
      );
      expect(readinessConfidenceOf(r), ReadinessConfidence.full);
    });
  });

  test('only full applies on its own', () {
    expect(
      [for (final c in ReadinessConfidence.values) c.appliesOnItsOwn],
      [false, false, false, true],
    );
  });
}
