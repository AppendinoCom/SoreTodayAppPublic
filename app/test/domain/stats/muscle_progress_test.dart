import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/run/week_kinds.dart';
import 'package:soretoday/domain/stats/muscle_progress.dart';
import 'package:soretoday/domain/stats/strength_trend.dart';

import '../../support/workout_builders.dart';

const _exercises = {
  'bench': Exercise(
    id: 'bench',
    name: 'Bench Press',
    primaryMuscles: [Muscle.chest],
    secondaryMuscles: [Muscle.triceps],
  ),
  'incline': Exercise(
    id: 'incline',
    name: 'Incline Press',
    primaryMuscles: [Muscle.chest],
  ),
  'fly': Exercise(id: 'fly', name: 'Cable Fly', primaryMuscles: [Muscle.chest]),
  'squat': Exercise(id: 'squat', name: 'Squat', primaryMuscles: [Muscle.quads]),
  'curl': Exercise(id: 'curl', name: 'Curl', primaryMuscles: [Muscle.biceps]),
  'pullup': Exercise(
    id: 'pullup',
    name: 'Pull-up',
    primaryMuscles: [Muscle.lats],
  ),
  'row': Exercise(id: 'row', name: 'Row', primaryMuscles: [Muscle.midBack]),
};

/// Wednesday 9 December 2026, evening.
final _now = DateTime(2026, 12, 9, 20);
final _window = ProgressWindow(now: _now);

/// One workout [weeksAgo] weeks (and [days] days) before now.
DateTime _day(int weeksAgo, [int days = 0]) =>
    _now.subtract(Duration(days: 7 * weeksAgo + days));

/// [count] straight sets of `weight × reps`, after a warm-up.
List<LoggedSet> _sets(num weight, int reps, {int count = 3, num? rir}) => [
  loggedSet(weight * 0.5, 10, type: SetType.warmup),
  for (var i = 0; i < count; i++) loggedSet(weight, reps, index: i, rir: rir),
];

/// Weekly sessions over the 8-week window, week 7 (oldest) to week 0;
/// [sessionOf] gives the exercises of a week, or `null` for a week off.
List<Workout> _weeks(Map<String, List<LoggedSet>>? Function(int) sessionOf) => [
  for (var week = 7; week >= 0; week--)
    if (sessionOf(week) case final exercises?)
      workoutOn(_day(week, 1), exercises),
];

MuscleProgress _of(List<MuscleProgress> all, String muscle) =>
    all.firstWhere((p) => p.muscle == muscle);

List<MuscleProgress> _progress(
  List<Workout> workouts, {
  WeekKinds weekKinds = const WeekKinds(),
}) => muscleProgressOf(workouts, _exercises, _window, weekKinds: weekKinds);

void main() {
  test('more weight for the same reps is progress', () {
    final workouts = _weeks((week) => {'bench': _sets(week >= 4 ? 80 : 85, 8)});
    final chest = _of(_progress(workouts), Muscle.chest);
    expect(chest.status, MuscleStatus.progressing);
    expect(chest.change, closeTo(85 / 80 - 1, 1e-9));
    expect(chest.best!.earlier.weight, 80);
    expect(chest.best!.recent.weight, 85);
  });

  test('more reps at the same weight and RIR is progress', () {
    final workouts = _weeks(
      (week) => {'bench': _sets(80, week >= 4 ? 8 : 10, rir: 2)},
    );
    final chest = _of(_progress(workouts), Muscle.chest);
    expect(chest.status, MuscleStatus.progressing);
    expect(chest.best!.countsRir, isTrue);
  });

  test('the same reps with fewer in reserve is no progress', () {
    // 80 × 8 @ RIR 3 is worth 11 reps; 80 × 8 @ RIR 0 is worth 8.
    final workouts = _weeks(
      (week) => {'bench': _sets(80, 8, rir: week >= 4 ? 3 : 0)},
    );
    expect(
      _of(_progress(workouts), Muscle.chest).status,
      MuscleStatus.declining,
    );
  });

  test('RIR counts only where every compared set has one', () {
    final workouts = _weeks(
      (week) => {'bench': _sets(80, 8, rir: week >= 4 ? 3 : null)},
    );
    final chest = _of(_progress(workouts), Muscle.chest);
    expect(chest.best!.countsRir, isFalse);
    expect(chest.status, isNot(MuscleStatus.declining));
  });

  test('warm-ups never count, however heavy', () {
    final workouts = _weeks(
      (week) => {
        'bench': [
          if (week < 4) loggedSet(120, 5, type: SetType.warmup),
          ..._sets(80, 8),
        ],
      },
    );
    final chest = _of(_progress(workouts), Muscle.chest);
    expect(chest.change, 0);
    expect(chest.lifts.single.recent.weight, 80);
  });

  test('the same numbers on the same work stagnate', () {
    final workouts = _weeks((week) => {'bench': _sets(80, 8)});
    expect(
      _of(_progress(workouts), Muscle.chest).status,
      MuscleStatus.stagnating,
    );
  });

  test('the same numbers on clearly less work hold', () {
    final workouts = _weeks(
      (week) => {'bench': _sets(80, 8, count: week >= 4 ? 5 : 2)},
    );
    final chest = _of(_progress(workouts), Muscle.chest);
    expect(chest.status, MuscleStatus.holding);
    expect(chest.setsChange, closeTo(2 / 5 - 1, 1e-9));
  });

  test('lifts going different ways hold', () {
    final workouts = _weeks(
      (week) => {
        'bench': _sets(week >= 4 ? 80 : 85, 8),
        'incline': _sets(week >= 4 ? 60 : 56, 8),
      },
    );
    final chest = _of(_progress(workouts), Muscle.chest);
    expect(chest.status, MuscleStatus.holding);
    expect(chest.best!.exerciseId, 'bench');
    expect(chest.worst!.exerciseId, 'incline');
  });

  test('one odd lift among three does not decide the muscle', () {
    final workouts = _weeks(
      (week) => {
        'bench': _sets(week >= 4 ? 80 : 84, 8),
        'incline': _sets(week >= 4 ? 60 : 63, 8),
        'fly': _sets(week >= 4 ? 20 : 16, 12),
      },
    );
    expect(
      _of(_progress(workouts), Muscle.chest).status,
      MuscleStatus.progressing,
    );
  });

  test('a small dip on one day is noise, not decline', () {
    // Best of each half counts: one bad recent session changes nothing.
    final workouts = _weeks((week) => {'bench': _sets(week == 0 ? 70 : 80, 8)});
    expect(_of(_progress(workouts), Muscle.chest).change, 0);
  });

  test('a swapped exercise gives no false alarm', () {
    // Bench for four weeks, then incline press at a lower weight.
    final workouts = _weeks(
      (week) => week >= 4 ? {'bench': _sets(90, 8)} : {'incline': _sets(60, 8)},
    );
    final chest = _of(_progress(workouts), Muscle.chest);
    expect(chest.status, MuscleStatus.notEnoughData);
    expect(chest.noTrendReason, NoTrendReason.tooFewSessions);
  });

  test('missed weeks give no false alarm', () {
    // Only two weeks trained in each half, same numbers, fewer weeks.
    final workouts = _weeks(
      (week) =>
          const {1, 2, 3, 6}.contains(week) ? null : {'bench': _sets(80, 8)},
    );
    final chest = _of(_progress(workouts), Muscle.chest);
    expect(chest.earlierSetsPerWeek, 3);
    expect(chest.recentSetsPerWeek, 3);
    expect(chest.status, MuscleStatus.stagnating);
  });

  test('a muscle not trained lately has no trend', () {
    final workouts = _weeks(
      (week) => {'bench': _sets(80, 8), if (week >= 4) 'squat': _sets(100, 5)},
    );
    final quads = _of(_progress(workouts), Muscle.quads);
    expect(quads.status, MuscleStatus.notEnoughData);
    expect(quads.noTrendReason, NoTrendReason.notTrainedRecently);
  });

  test('two sessions are too few to tell', () {
    final workouts = [
      workoutOn(_day(6), {'bench': _sets(80, 8)}),
      workoutOn(_day(1), {'bench': _sets(90, 8)}),
    ];
    expect(
      _of(_progress(workouts), Muscle.chest).noTrendReason,
      NoTrendReason.tooFewSessions,
    );
  });

  test('lifts without a weight have no loads to compare', () {
    final workouts = _weeks((week) => {'pullup': _sets(0, 8)});
    final lats = _of(_progress(workouts), Muscle.lats);
    expect(lats.status, MuscleStatus.notEnoughData);
    expect(lats.noTrendReason, NoTrendReason.noLoads);
  });

  test('sets past twelve reps give no one-rep-max trend', () {
    final workouts = _weeks((week) => {'curl': _sets(10, 20)});
    final sets = WindowSets.of(workouts, _window);
    expect(exerciseTrendOf('curl', sets), isNull);
    expect(keyLifts([?exerciseTrendOf('curl', sets, highReps: true)]), isEmpty);
  });

  test('the same high-rep work week after week is stagnation', () {
    final workouts = _weeks((week) => {'curl': _sets(10, 20)});
    final biceps = _of(_progress(workouts), Muscle.biceps);
    expect(biceps.status, MuscleStatus.stagnating);
    expect(biceps.lifts.single.measure, TrendMeasure.highReps);
  });

  test('more reps on a high-rep lift is progress', () {
    final workouts = _weeks((week) => {'curl': _sets(10, week >= 4 ? 15 : 18)});
    final biceps = _of(_progress(workouts), Muscle.biceps);
    expect(biceps.status, MuscleStatus.progressing);
    final lift = biceps.lifts.single;
    expect(lift.measure, TrendMeasure.highReps);
    expect((lift.earlier.reps, lift.recent.reps), (15, 18));
  });

  test('a lift moving past twelve reps is compared on one scale', () {
    // 12 reps before (a one-rep-max set), 15 after (none): both halves
    // use the high-rep score, so the extra reps count as progress.
    final workouts = _weeks((week) => {'curl': _sets(10, week >= 4 ? 12 : 15)});
    final biceps = _of(_progress(workouts), Muscle.biceps);
    expect(biceps.status, MuscleStatus.progressing);
    expect(biceps.lifts.single.measure, TrendMeasure.highReps);
  });

  test('a lighter high-rep lift is a decline', () {
    final workouts = _weeks((week) => {'curl': _sets(week >= 4 ? 12 : 10, 15)});
    expect(
      _of(_progress(workouts), Muscle.biceps).status,
      MuscleStatus.declining,
    );
  });

  test('high-rep work with too few sessions says so', () {
    final workouts = _weeks(
      (week) => week == 5 || week == 1 ? {'curl': _sets(10, 20)} : null,
    );
    final biceps = _of(_progress(workouts), Muscle.biceps);
    expect(biceps.noTrendReason, NoTrendReason.tooFewSessions);
  });

  test('deload weeks are left out', () {
    const program = Program(
      id: 'p',
      name: 'P',
      weeks: [
        ProgramWeek(),
        ProgramWeek(kind: WeekKind.deload),
      ],
    );
    final kinds = WeekKinds.of([program]);
    ProgramPosition at(int week) =>
        ProgramPosition(programId: 'p', cycle: 1, weekNumber: week, dayId: 'd');
    final workouts = [
      for (var week = 7; week >= 1; week--)
        workoutOn(_day(week, 1), {'bench': _sets(80, 8)}, position: at(1)),
      workoutOn(_day(0, 1), {'bench': _sets(50, 8)}, position: at(2)),
    ];
    expect(_of(_progress(workouts, weekKinds: kinds), Muscle.chest).change, 0);
    expect(
      _of(_progress(workouts), Muscle.chest).status,
      MuscleStatus.stagnating,
    );
  });

  test('only primary muscles are judged; worst news first', () {
    final workouts = _weeks(
      (week) => {
        'bench': _sets(week >= 4 ? 80 : 85, 8),
        'squat': _sets(week >= 4 ? 100 : 90, 5),
        'row': _sets(60, 10),
      },
    );
    final all = _progress(workouts);
    expect(all.map((p) => p.muscle), [
      Muscle.quads,
      Muscle.midBack,
      Muscle.chest,
    ]);
    expect(all.first.status, MuscleStatus.declining);
  });

  test('training outside the window is not read', () {
    final workouts = [
      workoutOn(_now.subtract(const Duration(days: 70)), {
        'bench': _sets(200, 1),
      }),
    ];
    expect(_progress(workouts), isEmpty);
  });

  test('noisy data around a rising line still reads as progress', () {
    const noise = [0, -3, 2, -2, 1, -1, 3, 0];
    final workouts = _weeks(
      (week) => {'bench': _sets(80 + (7 - week) * 1.5 + noise[week], 8)},
    );
    expect(
      _of(_progress(workouts), Muscle.chest).status,
      MuscleStatus.progressing,
    );
  });
}
