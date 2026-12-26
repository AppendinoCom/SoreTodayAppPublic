import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/analysis/plan_analysis.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/stats/muscle_volume.dart';

import '../../support/analysis_builders.dart';

WeekTally _tally(List<Routine> days) => WeekTally.of(
  PlanWeek(
    days: [
      for (final (i, d) in days.indexed)
        PlanDay(id: d.id, routine: d, position: i * 2),
    ],
  ),
  analysisExercises,
);

void main() {
  group('the week of a program', () {
    test('puts each day on its scheduled weekday and skips rest', () {
      final week = weekOfProgram(balancedProgram(), 1);
      expect(
        [for (final d in week.days) d.id],
        ['upperA', 'lowerA', 'upperB', 'lowerB'],
      );
      expect([for (final d in week.days) d.position], [0, 1, 3, 4]);
      expect(week.spanDays, 7);
      expect(week.weekNumber, 1);
    });

    test('resolves each week with its own patches and kind', () {
      final program = balancedProgram(deloadWeek: 2);
      final normal = weekOfProgram(program, 1);
      final deload = weekOfProgram(program, 2);
      expect(deload.kind, WeekKind.deload);
      int setsOf(PlanWeek w) => w.days.first.routine.slots.first.sets
          .where((s) => s.type == SetType.working)
          .length;
      expect(setsOf(normal), 4);
      expect(setsOf(deload), 2);
    });

    test('spreads a short cycle without schedule over seven days', () {
      final program = Program(
        id: 'p',
        name: 'Three days',
        days: [
          day('a', [work('bench', 3)]),
          day('b', [work('squat', 3)]),
          day('c', [work('row', 3)]),
        ],
      );
      final week = weekOfProgram(program, 1);
      expect(week.spanDays, 7);
      expect([for (final d in week.days) d.position], [0, 2, 4]);
      expect(week.weekNumber, isNull);
    });

    test('a schedule over two weeks halves what each day counts', () {
      final program = Program(
        id: 'p',
        name: 'Two weeks',
        days: [
          day('a', [work('bench', 4)]),
          day('rest', const []),
        ],
        schedule: [
          const ScheduleEntry(weekday: 1, dayId: 'a'),
          for (var w = 2; w <= 14; w++) ScheduleEntry(weekday: (w - 1) % 7 + 1),
        ],
      );
      final week = weekOfProgram(program, 1);
      expect(week.spanDays, 14);
      expect(week.perWeek, 0.5);
      final tally = WeekTally.of(week, analysisExercises);
      expect(tally.weeklySets(Muscle.chest), 2);
    });
  });

  test('a week plan places routines on their weekdays', () {
    final week = weekOfPlan(balancedWeekPlan, routinesById(balancedDays()));
    expect([for (final d in week.days) d.id], ['1', '2', '4', '5']);
    expect([for (final d in week.days) d.position], [0, 1, 3, 4]);
    expect(week.isSession, isFalse);
  });

  test('a routine on its own is a session', () {
    final week = sessionOf(balancedDays().first);
    expect(week.isSession, isTrue);
    expect(week.days, hasLength(1));
  });

  group('counting work sets', () {
    test('warm-ups never count as work sets', () {
      final tally = _tally([
        day('d', [work('bench', 3, warmups: 4)]),
      ]);
      expect(tally.days.single.workSets, 3);
      expect(tally.weeklySets(Muscle.chest), 3);
    });

    test('a set extension counts half, a cardio set nothing', () {
      expect(plannedSetCredit(const PlannedSet(type: SetType.drop)), 0.5);
      expect(plannedSetCredit(const PlannedSet(type: SetType.warmup)), 0);
      expect(
        plannedSetCredit(
          const PlannedSet(
            cardio: CardioTarget(kind: SegmentKind.work, effort: 5),
          ),
        ),
        0,
      );
      expect(plannedSetCredit(const PlannedSet()), 1);
    });

    test('a helper muscle counts by the shared helper-muscle share', () {
      final tally = _tally([
        day('d', [work('bench', 4)]),
      ]);
      expect(tally.weeklySets(Muscle.triceps), 4 * secondaryVolumeShare);
    });

    test('rows and pulldowns are back sets, once each', () {
      final tally = _tally([
        day('d', [work('row', 3), work('pulldown', 2)]),
      ]);
      expect(tally.weeklySets(Muscle.back), 5);
      expect(tally.weeklySets(Muscle.lats), 5);
      expect(tally.weeklySets(Muscle.midBack), 3);
    });

    test('names the causes of a muscle, most first', () {
      final tally = _tally([
        day('a', [work('bench', 2)]),
        day('b', [work('bench', 4), work('fly', 3)]),
      ]);
      final causes = tally.causesOf(Muscle.chest);
      expect(
        [for (final c in causes) (c.dayId, c.exerciseId, c.sets)],
        [('b', 'bench', 4.0), ('b', 'fly', 3.0), ('a', 'bench', 2.0)],
      );
    });

    test('an exercise the rules cannot place is not classified', () {
      final tally = _tally([
        day('d', [work('mystery', 3), work('unknown', 2), work('bench', 2)]),
      ]);
      expect(
        [for (final s in tally.unclassified) s.exerciseId],
        ['mystery', 'unknown'],
      );
      // Its muscles still get their sets.
      expect(tally.weeklySets(Muscle.quads), 3);
    });

    test('reps sort into heavy, moderate and light', () {
      PlannedSet reps(String r) => PlannedSet.fromJson({'reps': r});
      expect(repBandOf(reps('3-5')), RepBand.heavy);
      expect(repBandOf(reps('6-8')), RepBand.moderate);
      expect(repBandOf(reps('12')), RepBand.moderate);
      expect(repBandOf(reps('15-20')), RepBand.light);
      expect(repBandOf(reps('AMRAP')), isNull);
      expect(repBandOf(const PlannedSet()), isNull);
    });

    test('a slot logged by distance is no muscle work', () {
      final slot = Slot(
        id: 's',
        exerciseId: 'squat',
        inputMode: SetInputMode.distance,
        sets: const [PlannedSet(meters: 1000)],
      );
      expect(countsAsMuscleWork(analysisExercises['squat']!, slot), isFalse);
    });
  });
}
