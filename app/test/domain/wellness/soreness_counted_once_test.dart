import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/wellness/readiness.dart';
import 'package:soretoday/domain/wellness/readiness_advice.dart';
import 'package:soretoday/domain/wellness/readiness_plan.dart';

import 'readiness_plan_fixtures.dart';

ReadinessPlan _plan(Readiness r, {ReadinessBand? yesterday}) => readinessPlanOf(
  readiness: r,
  yesterday: yesterday,
  liftingPlanned: true,
  cardioPlanned: false,
  settings: const ReadinessPlanSettings(adjusts: true),
);

ReadinessLine _line(Readiness r) => readinessLineOf(
  readiness: r,
  hardSessionPlanned: false,
  liftingPlanned: true,
  cardioPlanned: false,
  holdZone: inHoldZone(r),
  load: null,
  sleepDebt: 0,
  before: const [],
);

/// Soreness is counted once (READINESS_PLAN.md §11.6 rule 4): the
/// recovery model already spares sore muscles, so soreness alone never
/// makes a day lighter.
void main() {
  test('Low from soreness: hold, and line 3 stays', () {
    // Check-in only: logged sleep 38, rested 2, soreness 5, stress 3.
    final r = fromCheckIn(rested: 2, soreness: 5, stress: 3, sleep: 38);
    expect(r.part(ReadinessPartKind.body)!.points, closeTo(25, 0.01));
    expect(r.score, 33);
    expect(r.band, ReadinessBand.low);
    final neutral = withSoreness(r, 3);
    expect(neutral.part(ReadinessPartKind.body)!.points, closeTo(41.7, 0.05));
    expect(neutral.score, 40);
    expect(lowFromSorenessAlone(r), isTrue);
    expect(_plan(r).level, ReadinessLevel.hold);
    expect(_line(r), ReadinessLine.low);
  });

  test('Low from the night: lighter', () {
    // Check-in only: logged sleep 25, rested 2, soreness 3, stress 3.
    final r = fromCheckIn(rested: 2, soreness: 3, stress: 3, sleep: 25);
    expect(r.part(ReadinessPartKind.body)!.points, closeTo(41.7, 0.05));
    expect(r.score, 32);
    expect(lowFromSorenessAlone(r), isFalse);
    expect(_plan(r).level, ReadinessLevel.lighter);
  });

  test('sore and tired: still Low at neutral soreness, lighter', () {
    final r = fromCheckIn(rested: 1, soreness: 5, stress: 4);
    expect(withSoreness(r, 3).band, ReadinessBand.low);
    expect(_plan(r).level, ReadinessLevel.lighter);
  });

  test('a soreness-only Low after a Low day is not rest first', () {
    final r = fromCheckIn(rested: 2, soreness: 5, stress: 3, sleep: 38);
    final plan = _plan(r, yesterday: ReadinessBand.low);
    expect(plan.level, ReadinessLevel.hold);
    expect(plan.restFirst, isFalse);
  });

  test('the watch too: heart parts and a sore check-in', () {
    final r = fromWatch(
      hrvMs: 38,
      bpm: 59,
      sleep: 50,
      checkIn: planCheckIn(rested: 3, soreness: 5, stress: 3),
    );
    expect(r.band, ReadinessBand.low);
    expect(withSoreness(r, 3).band, isNot(ReadinessBand.low));
    expect(_plan(r).level, ReadinessLevel.hold);
  });

  test('body signals off stay lighter whatever the soreness', () {
    final r = withWarnings(
      fromCheckIn(rested: 2, soreness: 5, stress: 3, sleep: 38),
    );
    expect(_plan(r).level, ReadinessLevel.lighter);
  });

  test('without a check-in nothing is worked out again', () {
    final r = fromWatch(hrvMs: 30, bpm: 70, sleep: 30);
    expect(r.soreness, isNull);
    expect(identical(withSoreness(r, 3), r), isTrue);
    expect(lowFromSorenessAlone(r), isFalse);
    expect(_plan(r).level, ReadinessLevel.lighter);
  });
}
