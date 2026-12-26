import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/analysis/plan_analysis.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/profile/training_profile.dart';
import 'package:soretoday/domain/week_plan/week_plan.dart';

import '../../support/analysis_builders.dart';

/// [days] on the given weekdays (Monday first by default, every other
/// day).
PlanWeek _week(
  List<Routine> days, {
  List<int>? positions,
  WeekKind kind = WeekKind.normal,
}) => PlanWeek(
  kind: kind,
  days: [
    for (final (i, d) in days.indexed)
      PlanDay(id: d.id, routine: d, position: positions?[i] ?? i * 2),
  ],
);

WeekAnalysis _analyze(
  PlanWeek week, {
  TrainingGoal goal = TrainingGoal.buildMuscle,
  ExperienceLevel level = ExperienceLevel.intermediate,
  int? minutes,
}) => analyzeWeek(
  week,
  analysisExercises,
  AnalysisSettings(goal: goal, level: level, sessionMinutes: minutes),
);

List<Finding> _of(WeekAnalysis a, CheckKind kind) => [
  for (final f in a.findings)
    if (f.kind == kind) f,
];

Finding _muscle(WeekAnalysis a, CheckKind kind, String muscle) =>
    _of(a, kind).singleWhere((f) => f.muscle == muscle);

final _balanced = weekOfPlan(balancedWeekPlan, routinesById(balancedDays()));
final _faulty = weekOfPlan(
  const WeekPlan({1: 'chest1', 2: 'chest2'}),
  routinesById(faultyDays()),
);

void main() {
  test('a balanced split is on target in every check', () {
    final a = _analyze(_balanced, minutes: 60);
    expect(a.summary.issues, isEmpty);
    expect(a.summary.count(CheckStatus.onTarget), 10);
  });

  group('weekly volume', () {
    test('too little for a big muscle is worth a look, far too little '
        'holds the plan back', () {
      final a = _analyze(
        _week([
          day('d', [work('bench', 6), work('squat', 2)]),
        ]),
      );
      final chest = _muscle(a, CheckKind.muscleVolume, Muscle.chest);
      expect(chest.status, CheckStatus.worthALook);
      expect(chest.deviation, Deviation.low);
      expect(chest.target, const Band(10, 20));
      expect((chest.fix! as AddMuscleSets).sets, 4);
      final quads = _muscle(a, CheckKind.muscleVolume, Muscle.quads);
      expect(quads.status, CheckStatus.holdingBack);
      final back = _muscle(a, CheckKind.muscleVolume, Muscle.back);
      expect(back.deviation, Deviation.missing);
    });

    test('a small muscle never holds the plan back on its own', () {
      final a = _analyze(
        _week([
          day('d', [work('bench', 12)]),
        ]),
      );
      final calves = _muscle(a, CheckKind.muscleVolume, Muscle.calves);
      expect(calves.status, CheckStatus.worthALook);
      expect(calves.target, const Band(5, 20));
    });

    test('too much is worth a look, far too much holds the plan back', () {
      final a = _analyze(_faulty);
      final chest = _muscle(a, CheckKind.muscleVolume, Muscle.chest);
      expect(chest.value, 40);
      expect(chest.status, CheckStatus.holdingBack);
      expect((chest.fix! as RemoveMuscleSets).sets, 20);
      expect(chest.causes.first.exerciseId, 'bench');
    });

    test('in a deload week less is the point', () {
      final a = _analyze(
        _week([
          day('d', [work('bench', 4)]),
        ], kind: WeekKind.deload),
      );
      expect(
        _of(
          a,
          CheckKind.muscleVolume,
        ).where((f) => f.deviation == Deviation.low),
        isEmpty,
      );
    });

    test('the band depends on goal and level', () {
      final week = _week([
        day('d', [work('bench', 7)]),
      ]);
      Band band(TrainingGoal goal, ExperienceLevel level) =>
          standardFor(goal, level).weeklyBandOf(Muscle.chest);
      expect(
        band(TrainingGoal.buildMuscle, ExperienceLevel.beginner),
        isNot(band(TrainingGoal.buildMuscle, ExperienceLevel.advanced)),
      );
      expect(
        band(TrainingGoal.generalFitness, ExperienceLevel.intermediate),
        isNot(band(TrainingGoal.buildMuscle, ExperienceLevel.intermediate)),
      );
      final fitness = _analyze(week, goal: TrainingGoal.generalFitness);
      expect(
        _of(
          fitness,
          CheckKind.muscleVolume,
        ).any((f) => f.muscle == Muscle.chest),
        isFalse,
      );
    });
  });

  test('a big muscle trained once a week is worth a look', () {
    final a = _analyze(
      _week([
        day('a', [work('bench', 12)]),
        day('b', [work('squat', 6)]),
        day('c', [work('squat', 6)]),
      ]),
    );
    final chest = _muscle(a, CheckKind.muscleFrequency, Muscle.chest);
    expect(chest.value, 1);
    expect(chest.fix, isA<SpreadMuscle>());
    expect(
      _of(a, CheckKind.muscleFrequency).any((f) => f.muscle == Muscle.quads),
      isFalse,
    );
  });

  group('movement patterns', () {
    test('a missing pattern is worth a look', () {
      final a = _analyze(
        _week([
          day('d', [
            work('bench', 3),
            work('ohp', 3),
            work('row', 3),
            work('pulldown', 3),
            work('squat', 3),
          ]),
        ]),
      );
      final missing = _of(a, CheckKind.movementPatterns).single;
      expect(missing.pattern, MovementPattern.hinge);
      expect(missing.status, CheckStatus.worthALook);
      expect((missing.fix! as AddPattern).pattern, MovementPattern.hinge);
    });

    test('three or more missing hold the plan back', () {
      final a = _analyze(_faulty);
      final missing = _of(a, CheckKind.movementPatterns);
      expect(missing, hasLength(4));
      expect(missing.every((f) => f.status == CheckStatus.holdingBack), isTrue);
    });

    test('an exercise that is not classified is left out, never '
        'penalised', () {
      final a = _analyze(
        _week([
          day('d', [work('mystery', 10), work('bench', 3)]),
        ]),
      );
      final squat = _of(
        a,
        CheckKind.movementPatterns,
      ).singleWhere((f) => f.pattern == MovementPattern.squat);
      expect(squat.deviation, Deviation.missing);
      final quadHinge = _of(a, CheckKind.quadHingeBalance).single;
      expect(quadHinge.value, 0);
      expect(quadHinge.status, CheckStatus.onTarget);
      expect(a.tally.unclassified.single.exerciseId, 'mystery');
    });
  });

  group('balance is a guideline', () {
    test('no pulling at all is only worth a look', () {
      final a = _analyze(_faulty);
      final balance = _of(a, CheckKind.pushPullBalance).single;
      expect(balance.isGuideline, isTrue);
      expect(balance.status, CheckStatus.worthALook);
      expect(balance.deviation, Deviation.low);
      final fix = balance.fix! as AddBalanceSets;
      expect(fix.side, BalanceSide.pull);
      expect(fix.sets, 45);
    });

    test('too much hinge asks for more quad work', () {
      final a = _analyze(
        _week([
          day('d', [work('rdl', 6), work('legcurl', 6), work('squat', 2)]),
        ]),
      );
      final balance = _of(a, CheckKind.quadHingeBalance).single;
      expect(balance.deviation, Deviation.high);
      expect((balance.fix! as AddBalanceSets).side, BalanceSide.quad);
    });
  });

  group('rep mix', () {
    test('mostly very heavy is worth a look when building muscle', () {
      final finding = _of(_analyze(_faulty), CheckKind.repRangeMix).single;
      expect(finding.status, CheckStatus.worthALook);
      expect((finding.fix! as AddRepBand).band, RepBand.moderate);
    });

    test('no heavy work on the big lifts holds a strength plan back', () {
      final some = _of(
        _analyze(
          _week([
            day('d', [work('squat', 1, reps: '3'), work('bench', 7)]),
          ]),
          goal: TrainingGoal.getStronger,
        ),
        CheckKind.repRangeMix,
      ).single;
      expect(some.status, CheckStatus.worthALook);
      expect(some.deviation, Deviation.low);
      final none = _of(
        _analyze(
          _week([
            day('d', [work('squat', 4), work('bench', 4)]),
          ]),
          goal: TrainingGoal.getStronger,
        ),
        CheckKind.repRangeMix,
      ).single;
      expect(none.status, CheckStatus.holdingBack);
      expect((none.fix! as AddRepBand).band, RepBand.heavy);
    });
  });

  group('spacing', () {
    test('a slow muscle hard on two days in a row', () {
      final a = _analyze(_faulty);
      final pair = _of(a, CheckKind.backToBack).single;
      expect(pair.muscle, Muscle.chest);
      expect((pair.dayId, pair.otherDayId), ('1', '2'));
      expect(pair.status, CheckStatus.holdingBack);
      final fix = pair.fix! as SpaceDaysApart;
      expect((fix.firstDayId, fix.nextDayId), ('1', '2'));
    });

    test('Sunday and Monday are back to back too', () {
      final a = _analyze(
        _week(
          [
            day('mon', [work('squat', 5)]),
            day('sun', [work('squat', 5)]),
          ],
          positions: [0, 6],
        ),
      );
      final pair = _of(a, CheckKind.backToBack).single;
      expect((pair.dayId, pair.otherDayId), ('sun', 'mon'));
      expect(pair.status, CheckStatus.worthALook);
    });

    test('too many sets of one muscle in one session', () {
      final a = _analyze(_faulty);
      final heavy = _of(a, CheckKind.sessionMuscleSets);
      expect(heavy, hasLength(2));
      final fix = heavy.first.fix! as MoveSetsToAnotherDay;
      expect((fix.muscle, fix.sets), (Muscle.chest, 9));
    });
  });

  group('sessions', () {
    test('too many work sets in a session', () {
      final finding = _of(_analyze(_faulty), CheckKind.sessionWorkload).first;
      expect(finding.value, 30);
      expect((finding.fix! as TrimSets).sets, 4);
    });

    test('time is graded only when the lifter gave it', () {
      expect(_of(_analyze(_faulty), CheckKind.sessionTime), isEmpty);
      final over = _of(_analyze(_faulty, minutes: 45), CheckKind.sessionTime);
      expect(over.first.status, CheckStatus.holdingBack);
      expect((over.first.fix! as TrimMinutes).minutes, 25);
    });

    test('a routine on its own gets only what a session can say', () {
      final a = _analyze(sessionOf(faultyDays().first), minutes: 60);
      expect(a.summary.statuses.keys.toSet(), {
        CheckKind.sessionMuscleSets,
        CheckKind.sessionWorkload,
        CheckKind.sessionTime,
      });
      expect(a.findings.every((f) => !f.kind.needsWeek), isTrue);
    });

    test('an empty plan has nothing to grade', () {
      final a = _analyze(const PlanWeek(days: []));
      expect(a.findings, isEmpty);
      expect(a.summary.worst, isNull);
    });
  });

  group('a strength goal', () {
    test('grades the main lifts first', () {
      final a = _analyze(_faulty, goal: TrainingGoal.getStronger);
      expect(a.findings.first.kind, CheckKind.keyLift);
      final lifts = _of(a, CheckKind.keyLift);
      expect(
        {for (final f in lifts) f.lift},
        {KeyLift.squat, KeyLift.deadlift},
      );
      expect(lifts.every((f) => f.deviation == Deviation.missing), isTrue);
    });

    test('a lift trained once a week asks for a second day', () {
      final a = _analyze(_balanced, goal: TrainingGoal.getStronger);
      final ohp = _of(a, CheckKind.keyLift).single;
      expect(ohp.lift, KeyLift.overheadPress);
      expect((ohp.value, ohp.secondValue), (3.0, 1.0));
      expect(ohp.fix, isA<AddKeyLiftSets>());
    });

    test('muscle volume never holds a strength plan back', () {
      final a = _analyze(_faulty, goal: TrainingGoal.getStronger);
      expect(
        _of(a, CheckKind.muscleVolume).map((f) => f.status),
        everyElement(isNot(CheckStatus.holdingBack)),
      );
    });

    test('other goals do not grade main lifts', () {
      expect(_of(_analyze(_faulty), CheckKind.keyLift), isEmpty);
    });
  });

  test('missing RIR on a set is never a finding', () {
    final withRir = _analyze(
      weekOfPlan(balancedWeekPlan, routinesById(balancedDays(rir: 2))),
    );
    final without = _analyze(_balanced);
    expect(
      [for (final f in without.findings) f.key],
      [for (final f in withRir.findings) f.key],
    );
    expect(
      without.findings.any((f) => f.kind == CheckKind.effortTargets),
      isFalse,
    );
  });

  test('findings come worst first, and the summary counts what is listed', () {
    final a = _analyze(_faulty, minutes: 60);
    final statuses = [for (final f in a.findings) f.status.index];
    expect(statuses, [...statuses]..sort((x, y) => y.compareTo(x)));
    final s = a.summary;
    expect(
      s.count(CheckStatus.worthALook) + s.count(CheckStatus.holdingBack),
      s.issues.length,
    );
    expect(s.count(CheckStatus.onTarget), s.onTarget.length);
    expect(s.worst!.status, CheckStatus.holdingBack);
  });
}
