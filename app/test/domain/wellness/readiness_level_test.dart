import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/wellness/readiness.dart';
import 'package:soretoday/domain/wellness/readiness_confidence.dart';
import 'package:soretoday/domain/wellness/readiness_plan.dart';

import 'readiness_plan_fixtures.dart';

ReadinessPlan _plan(
  Readiness? r, {
  ReadinessBand? yesterday,
  bool lifting = true,
  bool cardio = false,
  bool adjusts = true,
  bool onItsOwn = false,
  bool answered = false,
  bool started = false,
}) => readinessPlanOf(
  readiness: r,
  yesterday: yesterday,
  liftingPlanned: lifting,
  cardioPlanned: cardio,
  settings: ReadinessPlanSettings(adjusts: adjusts, applyOnItsOwn: onItsOwn),
  answered: answered,
  started: started,
);

void main() {
  group('the level from the band (READINESS_PLAN.md §11.3)', () {
    test('High is as planned, without an offer', () {
      final plan = _plan(highDay);
      expect(highDay.band, ReadinessBand.high);
      expect(plan.level, ReadinessLevel.asPlanned);
      expect(plan.offered, isFalse);
    });

    test('Moderate from 50 is as planned', () {
      expect(moderateDay.score, 58);
      expect(_plan(moderateDay).level, ReadinessLevel.asPlanned);
    });

    test('Moderate under 50 holds the weights', () {
      expect(holdDay.score, 42);
      final plan = _plan(holdDay);
      expect(plan.level, ReadinessLevel.hold);
      expect(plan.restFirst, isFalse);
      expect(plan.offered, isTrue);
    });

    test('the lowest Moderate holds', () {
      // Body 50 with a logged Sleep 23: (23 × 0.28 + 50 × 0.2) / 0.48.
      final r = fromCheckIn(rested: 3, sleep: 23);
      expect(r.score, 34);
      expect(_plan(r).level, ReadinessLevel.hold);
    });

    test('Low is lighter', () {
      expect(lowDay.band, ReadinessBand.low);
      final plan = _plan(lowDay);
      expect(plan.level, ReadinessLevel.lighter);
      expect(plan.restFirst, isFalse);
      expect(plan.offered, isTrue);
    });
  });

  group('the edge of the hold zone', () {
    // Body 50 (rested 3, soreness 3, stress 3) with a logged Sleep score.
    test('49 holds', () {
      final r = fromCheckIn(rested: 3, sleep: 48);
      expect(r.score, 49);
      expect(inHoldZone(r), isTrue);
      expect(_plan(r).level, ReadinessLevel.hold);
    });

    test('50 is as planned', () {
      final r = fromCheckIn(rested: 3, sleep: 50);
      expect(r.score, 50);
      expect(inHoldZone(r), isFalse);
      expect(_plan(r).level, ReadinessLevel.asPlanned);
    });
  });

  group('body signals', () {
    test('off at High: lighter, rest first', () {
      final r = withWarnings(highDay);
      expect(r.band, ReadinessBand.high);
      expect(r.bodySignalsOff, isTrue);
      final plan = _plan(r);
      expect(plan.level, ReadinessLevel.lighter);
      expect(plan.restFirst, isTrue);
      expect(plan.offered, isTrue);
    });

    test('off at Moderate: lighter, not hold', () {
      expect(_plan(withWarnings(moderateDay)).level, ReadinessLevel.lighter);
    });

    test('a warning under the threshold changes nothing', () {
      final r = withWarnings(highDay, points: 4);
      expect(r.bodySignalsOff, isFalse);
      expect(_plan(r).level, ReadinessLevel.asPlanned);
    });
  });

  group('two Low days', () {
    test('Low after Low: rest first', () {
      final plan = _plan(lowDay, yesterday: ReadinessBand.low);
      expect(plan.level, ReadinessLevel.lighter);
      expect(plan.restFirst, isTrue);
    });

    test('Low after Moderate or no score: not rest first', () {
      expect(_plan(lowDay, yesterday: ReadinessBand.moderate).restFirst, false);
      expect(_plan(lowDay).restFirst, isFalse);
    });

    test('a hold day after Low: not rest first', () {
      expect(_plan(holdDay, yesterday: ReadinessBand.low).restFirst, isFalse);
    });
  });

  group('whether the day asks', () {
    test('cardio alone counts as something planned', () {
      expect(_plan(lowDay, lifting: false, cardio: true).offered, isTrue);
    });

    test('nothing planned: no offer, the level stays', () {
      final plan = _plan(lowDay, lifting: false);
      expect(plan.level, ReadinessLevel.lighter);
      expect(plan.offered, isFalse);
    });

    test('Readiness adjusts off: no offer', () {
      expect(_plan(lowDay, adjusts: false).offered, isFalse);
    });

    test('answered or a workout started: no offer', () {
      expect(_plan(lowDay, answered: true).offered, isFalse);
      expect(_plan(holdDay, started: true).offered, isFalse);
    });

    test('no Readiness: as planned, no score, no offer', () {
      final plan = _plan(null);
      expect(plan.level, ReadinessLevel.asPlanned);
      expect(plan.confidence, ReadinessConfidence.noScore);
      expect(plan.offered, isFalse);
    });
  });

  group('applying on its own', () {
    test('only at full confidence and when chosen', () {
      final full = fromWatch(hrvMs: 30, bpm: 70, sleep: 30);
      expect(full.band, ReadinessBand.low);
      expect(_plan(full, onItsOwn: true).appliesOnItsOwn, isTrue);
      expect(_plan(full).appliesOnItsOwn, isFalse);
    });

    test('never from the check-in alone', () {
      expect(_plan(lowDay, onItsOwn: true).appliesOnItsOwn, isFalse);
    });

    test('never without an offer', () {
      final full = fromWatch(sleep: 90);
      expect(full.band, ReadinessBand.high);
      expect(_plan(full, onItsOwn: true).appliesOnItsOwn, isFalse);
    });
  });
}
