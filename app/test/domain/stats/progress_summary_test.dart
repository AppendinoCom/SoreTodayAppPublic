import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/body_weight/body_weight.dart';
import 'package:soretoday/domain/body_weight/weight_rate.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/profile/training_profile.dart';
import 'package:soretoday/domain/stats/muscle_progress.dart';
import 'package:soretoday/domain/stats/progress_summary.dart';
import 'package:soretoday/domain/stats/strength_trend.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

import '../../support/workout_builders.dart';

final _now = DateTime(2026, 3, 18, 18);

Workout _daysAgo(int days, {String? id, int sets = 3}) =>
    workoutOn(_now.subtract(Duration(days: days)), {
      'press': [
        loggedSet(40, 10, type: SetType.warmup),
        for (var i = 0; i < sets; i++) loggedSet(80, 8, index: i + 1),
      ],
    }, id: id ?? 'w$days');

MuscleProgress _muscle(String name, MuscleStatus status) => MuscleProgress(
  muscle: name,
  status: status,
  lifts: const [],
  earlierSetsPerWeek: 10,
  recentSetsPerWeek: 10,
);

ExerciseTrend _lift(String id, double change) => ExerciseTrend(
  exerciseId: id,
  earlier: BestSet(weight: 100, reps: 5, estimate: 100, at: DateTime(2026)),
  recent: BestSet(
    weight: 100,
    reps: 5,
    estimate: 100 * (1 + change),
    at: DateTime(2026, 3),
  ),
  sessions: 6,
  countsRir: false,
);

WeightRate _rate(double perWeek) => WeightRate(
  kilogramsPerWeek: perWeek,
  latest: WeighIn(id: 'w', day: CalendarDay.of(_now), kilograms: 82.4),
  weighIns: 8,
  days: 26,
);

ProgressVerdict _verdict(
  TrainingGoal? goal, {
  List<Workout>? workouts,
  List<MuscleProgress> muscles = const [],
  List<ExerciseTrend> lifts = const [],
  WeightRate? rate,
}) => progressSummary(
  goal: goal,
  workouts: workouts ?? [_daysAgo(2), _daysAgo(9)],
  now: _now,
  muscles: muscles,
  lifts: lifts,
  weightRate: rate,
).verdict;

void main() {
  test('without any workout every goal says there is no data', () {
    for (final goal in [...TrainingGoal.values, null]) {
      expect(
        _verdict(goal, workouts: const []),
        ProgressVerdict.noData,
        reason: '$goal',
      );
    }
  });

  test('nothing trained in four weeks is said before any trend', () {
    expect(
      _verdict(TrainingGoal.getStronger, workouts: [_daysAgo(40)]),
      ProgressVerdict.nothingRecent,
    );
  });

  group('build muscle', () {
    const p = MuscleStatus.progressing;
    const h = MuscleStatus.holding;
    const d = MuscleStatus.declining;
    const n = MuscleStatus.notEnoughData;
    List<MuscleProgress> of(List<MuscleStatus> s) => [
      for (final (i, status) in s.indexed) _muscle('m$i', status),
    ];

    test('fewer than three assessed muscles is not enough', () {
      expect(
        _verdict(TrainingGoal.buildMuscle, muscles: of([p, p, n, n])),
        ProgressVerdict.notEnoughData,
      );
    });

    test('most going up grows, more down slips, else it holds', () {
      expect(
        _verdict(TrainingGoal.buildMuscle, muscles: of([p, p, h, d])),
        ProgressVerdict.muscleGrowing,
      );
      expect(
        _verdict(TrainingGoal.buildMuscle, muscles: of([p, d, d, h])),
        ProgressVerdict.muscleSlipping,
      );
      expect(
        _verdict(TrainingGoal.buildMuscle, muscles: of([p, h, h, h])),
        ProgressVerdict.muscleHolding,
      );
    });
  });

  group('get stronger', () {
    test('one lift cannot tell', () {
      expect(
        _verdict(TrainingGoal.getStronger, lifts: [_lift('a', 0.1)]),
        ProgressVerdict.notEnoughData,
      );
    });

    test('the median change decides, noise holds', () {
      final up = progressSummary(
        goal: TrainingGoal.getStronger,
        workouts: [_daysAgo(1)],
        now: _now,
        lifts: [_lift('a', 0.05), _lift('b', 0.03), _lift('c', -0.01)],
      );
      expect(up.verdict, ProgressVerdict.strengthUp);
      expect(up.change, closeTo(0.03, 1e-9));
      expect(
        _verdict(
          TrainingGoal.getStronger,
          lifts: [_lift('a', 0.01), _lift('b', -0.02)],
        ),
        ProgressVerdict.strengthHolding,
      );
      expect(
        _verdict(
          TrainingGoal.getStronger,
          lifts: [_lift('a', -0.05), _lift('b', -0.04)],
        ),
        ProgressVerdict.strengthDown,
      );
    });
  });

  group('lose fat', () {
    final kept = [_lift('a', 0), _lift('b', 0.01)];
    test('without a weight rate it cannot tell', () {
      expect(
        _verdict(TrainingGoal.loseFat, lifts: kept),
        ProgressVerdict.notEnoughData,
      );
    });

    test('the rate and the lifts together', () {
      expect(
        _verdict(TrainingGoal.loseFat, rate: _rate(-0.4), lifts: kept),
        ProgressVerdict.losingKeepingStrength,
      );
      expect(
        _verdict(
          TrainingGoal.loseFat,
          rate: _rate(-0.4),
          lifts: [_lift('a', -0.06), _lift('b', -0.05)],
        ),
        ProgressVerdict.losingStrengthSlipping,
      );
      expect(
        _verdict(TrainingGoal.loseFat, rate: _rate(-0.4)),
        ProgressVerdict.losing,
      );
      expect(
        _verdict(TrainingGoal.loseFat, rate: _rate(0.05)),
        ProgressVerdict.weightHolding,
      );
      expect(
        _verdict(TrainingGoal.loseFat, rate: _rate(0.3)),
        ProgressVerdict.weightGoingUp,
      );
    });

    test('its figures are the weight, the rate and the workouts', () {
      final summary = progressSummary(
        goal: TrainingGoal.loseFat,
        workouts: [_daysAgo(1), _daysAgo(3), _daysAgo(30)],
        now: _now,
        weightRate: _rate(-0.4),
      );
      expect(summary.figures.map((f) => f.kind), [
        SummaryFigureKind.bodyWeight,
        SummaryFigureKind.weightPerWeek,
        SummaryFigureKind.workouts,
      ]);
      expect(summary.figures.first.value, 82.4);
      expect(summary.figures.last.value, 2);
      expect(summary.figures.last.previous, 1);
    });
  });

  group('general fitness and no goal', () {
    for (final goal in [TrainingGoal.generalFitness, null]) {
      test('training days against the four weeks before ($goal)', () {
        expect(
          _verdict(goal, workouts: [_daysAgo(1), _daysAgo(3), _daysAgo(35)]),
          ProgressVerdict.trainingMore,
        );
        expect(
          _verdict(goal, workouts: [_daysAgo(1), _daysAgo(35)]),
          ProgressVerdict.trainingSteady,
        );
        expect(
          _verdict(goal, workouts: [_daysAgo(1), _daysAgo(33), _daysAgo(35)]),
          ProgressVerdict.trainingLess,
        );
        expect(
          _verdict(goal, workouts: [_daysAgo(1)]),
          ProgressVerdict.notEnoughData,
        );
      });
    }
  });

  test('figures count work sets only, records of the last four weeks', () {
    final summary = progressSummary(
      goal: TrainingGoal.buildMuscle,
      workouts: [_daysAgo(1, sets: 4), _daysAgo(10), _daysAgo(40, sets: 5)],
      now: _now,
      recordWorkoutIds: {'w1': 2, 'w40': 5},
    );
    final byKind = {for (final f in summary.figures) f.kind: f};
    expect(byKind[SummaryFigureKind.workouts]!.value, 2);
    expect(byKind[SummaryFigureKind.workouts]!.previous, 1);
    expect(byKind[SummaryFigureKind.hardSets]!.value, 7);
    expect(byKind[SummaryFigureKind.hardSets]!.previous, 5);
    expect(byKind[SummaryFigureKind.records]!.value, 2);
    expect(summary.weeks, hasLength(summaryWeeks));
  });
}
