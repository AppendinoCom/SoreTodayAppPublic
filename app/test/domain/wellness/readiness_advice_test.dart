import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/lighter_day.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/load_points.dart';
import 'package:soretoday/domain/wellness/readiness.dart';
import 'package:soretoday/domain/wellness/readiness_advice.dart';
import 'package:soretoday/domain/wellness/readiness_day.dart';
import 'package:soretoday/domain/wellness/sleep_day.dart';
import 'package:soretoday/domain/wellness/strain.dart';
import 'package:soretoday/domain/wellness/training_load.dart';

final _today = CalendarDay(2026, 12, 15);

CheckIn _checkIn(
  CalendarDay day,
  int rested, {
  int soreness = 3,
  int stress = 3,
}) => CheckIn(
  day: day,
  rested: rested,
  soreness: soreness,
  stress: stress,
  answeredAt: DateTime.utc(2026, 12, 1),
);

void main() {
  // The line of every day: readiness_lines_test.dart.

  // The day's offer: readiness_offer_rules_test.dart.

  test('not recovering well: Pushing or more and a 3-day mean under 50', () {
    expect(notRecoveringWell(LoadStatus.pushing, [40, 50, 55]), isTrue);
    expect(notRecoveringWell(LoadStatus.overreaching, [60, 50, 40]), isFalse);
    expect(notRecoveringWell(LoadStatus.building, [10, 10, 10]), isFalse);
    expect(notRecoveringWell(LoadStatus.pushing, [null, null, null]), isFalse);
    expect(notRecoveringWell(LoadStatus.pushing, [null, 45, null]), isTrue);
  });

  group('the Strain target (§4.2)', () {
    test('ranges by band', () {
      final high = strainTargetOf(ReadinessBand.high);
      expect((high.low, high.high), (55, 75));
      final moderate = strainTargetOf(ReadinessBand.moderate);
      expect((moderate.low, moderate.high), (40, 60));
      final low = strainTargetOf(ReadinessBand.low);
      expect((low.low, low.high), (0, 35));
    });

    test('a plan of 62 is in range on a High day, above on a Moderate', () {
      expect(
        strainTargetOf(ReadinessBand.high).place(62),
        StrainPlacement.inRange,
      );
      expect(
        strainTargetOf(ReadinessBand.moderate).place(62),
        StrainPlacement.above,
      );
      expect(
        strainTargetOf(ReadinessBand.high).place(30),
        StrainPlacement.under,
      );
    });
  });

  test('the plan in load points: hard, easy and warm-up sets, cardio', () {
    const plan = Routine(
      id: 'push',
      name: 'Push A',
      slots: [
        Slot(
          id: 'a',
          exerciseId: 'bench',
          sets: [
            PlannedSet(type: SetType.warmup),
            PlannedSet(rir: 2),
            PlannedSet(rir: 2),
            PlannedSet(rir: 4),
          ],
        ),
        Slot(
          id: 'b',
          exerciseId: 'bike',
          sets: [
            PlannedSet(
              seconds: 1200,
              cardio: CardioTarget(kind: SegmentKind.steady, effort: 3),
            ),
          ],
        ),
      ],
    );
    const exercises = {
      'bench': Exercise(
        id: 'bench',
        name: 'Bench Press',
        primaryMuscles: [Muscle.chest],
      ),
      'bike': Exercise(
        id: 'bike',
        name: 'Bike',
        inputMode: SetInputMode.distance,
      ),
    };
    // 2 × 3 + 1.5 = 7.5 lifting; 20 min at effort 3, zone 1 (0.4).
    expect(zoneOfEffort(3), 1);
    expect(plannedLoadOf(plan, exercises), closeTo(7.5 + 20 * 0.4, 1e-9));
    expect(plannedCardioLoad(30), 30);
  });

  test('Go lighter takes one working set off lifts with three or more', () {
    const plan = Routine(
      id: 'push',
      name: 'Push A',
      slots: [
        Slot(
          id: 'a',
          exerciseId: 'bench',
          sets: [
            PlannedSet(type: SetType.warmup),
            PlannedSet(),
            PlannedSet(),
            PlannedSet(),
            PlannedSet(),
          ],
        ),
        Slot(id: 'b', exerciseId: 'fly', sets: [PlannedSet(), PlannedSet()]),
      ],
    );
    final cut = lighterRemovals(plan, const {}, const Lighter.oneFewer(3));
    expect(cut.keys, ['a']);
    expect(cut['a']!.removed, [3]);
  });

  group('the history', () {
    test('each day from its own check-in and yesterday\'s Strain', () {
      final yesterday = _today.addDays(-1);
      final history = ReadinessHistory(
        sleep: SleepInputs(
          days: const {},
          checkIns: {
            _today: _checkIn(_today, 4, soreness: 2, stress: 2),
            yesterday: _checkIn(yesterday, 2),
          },
          loadPoints: (_) => 0,
          goal: 480,
        ),
        loads: {yesterday: const DayLoad(lifting: 300)},
      );
      final strain = dayStrainOf({
        yesterday: const DayLoad(lifting: 300),
      }, yesterday).strain;
      expect(strain, greaterThan(90));
      final today = history.on(_today)!;
      expect(today.loadPenalty, closeTo(0.5 * (strain - 70), 1e-9));
      expect(today.score, 61);
      expect(history.scoresUpTo(_today, 3), [null, 42, 61]);
      expect(history.bandsBefore(_today, 2), [ReadinessBand.moderate, null]);
    });
  });
}
