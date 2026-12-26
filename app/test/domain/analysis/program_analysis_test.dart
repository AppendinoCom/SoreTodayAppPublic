import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/analysis/plan_analysis.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/progression/progression_rule.dart';

import '../../support/analysis_builders.dart';

ProgramAnalysis _analyze(Program program) =>
    analyzeProgram(program, analysisExercises, const AnalysisSettings());

List<Finding> _of(ProgramAnalysis a, CheckKind kind) => [
  for (final f in a.summary.worstFirstFindings)
    if (f.kind == kind) f,
];

Program _plain({ProgressionRule? rule}) => Program(
  id: 'plain',
  name: 'Plain',
  days: [for (final d in balancedDays()) d.copyWith(progression: rule)],
);

Program _withWeeks(Program program, List<ProgramWeek> weeks) => Program(
  id: program.id,
  name: program.name,
  days: program.days,
  schedule: program.schedule,
  weeks: weeks,
);

/// What wants a change, and in which weeks.
List<String> _offTarget(ProgramAnalysis a) => [
  for (final f in a.summary.issues) '${f.key} in ${f.weeks}',
];

void main() {
  test('every week is analysed, the deload week visibly lighter', () {
    final a = _analyze(balancedProgram(deloadWeek: 4));
    expect(a.weeks, hasLength(6));
    expect([for (final v in a.volumes) v.weekNumber], [1, 2, 3, 4, 5, 6]);
    final deload = a.volumes[3];
    expect(deload.kind, WeekKind.deload);
    expect(deload.sets, lessThan(a.volumes[0].sets));
    expect(deload.averageRir, greaterThan(a.volumes[0].averageRir!));
    expect(_of(a, CheckKind.deload).single.status, CheckStatus.onTarget);
    expect(a.typicalWeekIndex, 0);
  });

  test('low volume in a deload week is no finding', () {
    final a = _analyze(balancedProgram(deloadWeek: 4));
    final deloadWeek = a.weeks[3];
    expect(
      deloadWeek.findings.where(
        (f) => f.kind == CheckKind.muscleVolume && f.deviation == Deviation.low,
      ),
      isEmpty,
    );
  });

  test('a week that tests the maxima is not graded as a usual one', () {
    final usual = balancedProgram(weeks: 4);
    Program endingIn(String label) => _withWeeks(usual, [
      ...usual.weeks,
      ProgramWeek(
        label: label,
        patches: {
          for (final day in usual.days)
            for (final slot in day.slots)
              slot.id: {
                'sets': [
                  {'x': 1, 'reps': '1'},
                ],
              },
        },
      ),
    ]);
    final heavy = _analyze(endingIn('Week 5'));
    expect(heavy.weeks.last.summary.issues, isNotEmpty);
    final test = _analyze(endingIn('Test Week'));
    expect(test.weeks.last.summary.issues, isEmpty);
    expect(
      test.weeks.last.summary.statuses.keys,
      heavy.weeks.last.summary.statuses.keys,
    );
    // The plan has to change what it had to without that week, no more.
    expect(_offTarget(test), _offTarget(_analyze(usual)));
    expect(test.weeks.last.tally.week.kind, WeekKind.normal);
  });

  test('a test week first is not the week to show', () {
    final usual = balancedProgram(weeks: 3);
    final [first, ...rest] = usual.weeks;
    final tested = _withWeeks(usual, [
      ProgramWeek(label: 'Max Testing Week', patches: first.patches),
      ...rest,
    ]);
    expect(_analyze(tested).typicalWeekIndex, 1);
  });

  test('a long program without a lighter week is worth a look', () {
    final finding = _of(_analyze(balancedProgram(weeks: 8)), CheckKind.deload);
    expect(finding.single.status, CheckStatus.worthALook);
    expect((finding.single.fix! as AddDeloadWeek).everyWeeks, 5);
    // A short one is fine without.
    expect(
      _of(_analyze(balancedProgram(weeks: 4)), CheckKind.deload).single.status,
      CheckStatus.onTarget,
    );
  });

  test('a deload week as hard as the others is worth a look', () {
    final program = balancedProgram(deloadWeek: 3);
    final same = Program(
      id: program.id,
      name: program.name,
      days: program.days,
      schedule: program.schedule,
      weeks: [
        for (final (i, week) in program.weeks.indexed)
          i == 2 ? const ProgramWeek(kind: WeekKind.deload) : week,
      ],
    );
    final finding = _of(_analyze(same), CheckKind.deload).single;
    expect(finding.status, CheckStatus.worthALook);
    expect((finding.fix! as LightenDeload).weekNumber, 3);
  });

  group('progression', () {
    test('weeks that change the plan progress', () {
      expect(
        _of(_analyze(balancedProgram()), CheckKind.progression).single.status,
        CheckStatus.onTarget,
      );
    });

    test('a plain split needs a progression rule', () {
      final none = _of(_analyze(_plain()), CheckKind.progression).single;
      expect(none.status, CheckStatus.worthALook);
      expect(none.fix, isA<AddProgression>());
      final ruled = _analyze(_plain(rule: ProgressionRule.doubleProgression));
      expect(
        _of(ruled, CheckKind.progression).single.status,
        CheckStatus.onTarget,
      );
    });
  });

  group('effort targets', () {
    test('a program of weeks that sets none is worth a look', () {
      final finding = _of(
        _analyze(balancedProgram(rir: null)),
        CheckKind.effortTargets,
      ).single;
      expect(finding.status, CheckStatus.worthALook);
      expect(finding.fix, isA<SetEffortTargets>());
    });

    test('one target anywhere is enough; a plain split needs none', () {
      expect(
        _of(_analyze(balancedProgram()), CheckKind.effortTargets).single.status,
        CheckStatus.onTarget,
      );
      expect(
        _of(_analyze(_plain()), CheckKind.effortTargets).single.status,
        CheckStatus.onTarget,
      );
    });

    test('a lifter who does not track effort is not asked for targets, '
        'unless the program tracks it', () {
      ProgramAnalysis analyze(Program program) => analyzeProgram(
        program,
        analysisExercises,
        const AnalysisSettings(tracksEffort: false),
      );
      final plain = balancedProgram(rir: null);
      expect(_of(analyze(plain), CheckKind.effortTargets), isEmpty);
      expect(
        _of(
          analyze(plain.withEffort(EffortTracking.on)),
          CheckKind.effortTargets,
        ),
        hasLength(1),
      );
      expect(
        _of(
          _analyze(plain.withEffort(EffortTracking.off)),
          CheckKind.effortTargets,
        ),
        isEmpty,
      );
    });
  });

  test('a finding says the weeks it shows in and where its numbers are '
      'from', () {
    final program = balancedProgram(deloadWeek: 4);
    final a = _analyze(program);
    final balance = _of(a, CheckKind.quadHingeBalance).single;
    expect(balance.status, CheckStatus.worthALook);
    expect(balance.weeks, [4]);
    expect(balance.week, 4);
    final onTarget = _of(a, CheckKind.muscleFrequency).single;
    expect(onTarget.status, CheckStatus.onTarget);
  });

  test('a program without weeks is one week', () {
    final a = _analyze(_plain());
    expect(a.weeks, hasLength(1));
    expect(a.weeks.single.week.weekNumber, isNull);
    expect(_of(a, CheckKind.deload), isEmpty);
  });

  test("the program's own exercises join the catalogue", () {
    final program = Program(
      id: 'own',
      name: 'Own',
      exercises: [
        analysisExercises['bench']!.copyWith(
          primaryMuscles: const [Muscle.chest],
        ),
      ],
      days: [
        day('d', [work('bench', 4)]),
      ],
    );
    final a = analyzeProgram(program, const {}, const AnalysisSettings());
    expect(a.weeks.single.tally.weeklySets(Muscle.chest), 4);
  });
}
