import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/plates/bar_kind.dart';
import 'package:soretoday/domain/plates/plate_loading.dart';
import 'package:soretoday/domain/progression/percent_load.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/tips/tip_history.dart';
import 'package:soretoday/domain/tips/weight_grid.dart';

final _now = DateTime.utc(2026, 12, 22, 18);
const _kg = WeightGrid(WeightUnit.kg);
const _squat = Exercise(id: 'squat', name: 'Back Squat');

Workout _workout(
  int daysAgo,
  List<(num, int)> sets, {
  String exercise = 'squat',
}) => Workout(
  id: 'w$daysAgo',
  startedAt: _now.subtract(Duration(days: daysAgo)),
  completedAt: _now.subtract(Duration(days: daysAgo)),
  exercises: [
    WorkoutExercise(
      exerciseId: exercise,
      sets: [
        for (final (index, (weight, reps)) in sets.indexed)
          LoggedSet(
            type: SetType.working,
            index: index,
            loggedAt: _now.subtract(Duration(days: daysAgo)),
            weight: weight,
            reps: reps,
          ),
      ],
    ),
  ],
);

PercentLoad? _load(
  List<Workout> workouts, {
  Exercise? exercise = _squat,
  String of = 'squat',
  WeightGrid grid = _kg,
  Map<String, DateTime> resets = const {},
}) => percentLoadOf(
  exercise,
  history: TrainingHistory(workouts: workouts, resets: resets).of(of),
  grid: grid,
  now: _now,
);

({double from, double to}) _of(PercentLoad? load, String percent) =>
    load!.of(PercentTarget.tryParse(percent)!);

void main() {
  test('the maximum times the percentage', () {
    final load = _load([
      _workout(7, [(120, 1)]),
    ]);
    expect(load?.max, 120);
    expect(_of(load, '75'), (from: 90, to: 90));
    expect(_of(load, '75-80'), (from: 90, to: 95));
    expect(_of(load, '110'), (from: 130, to: 130));
  });

  test('the maximum is the best estimate of the log', () {
    // 100 × 6 is 120 by Epley, more than the heavier single.
    final load = _load([
      _workout(20, [(110, 1)]),
      _workout(7, [(100, 6), (100, 5)]),
    ]);
    expect(load?.max, closeTo(120, 1e-9));
  });

  test('is taken down to what can be loaded, never up', () {
    final load = _load([
      _workout(7, [(123, 1)]),
    ]);
    // 98.4 kg is nearer to 97.5, 116.85 to 117.5.
    expect(_of(load, '80').from, 97.5);
    expect(_of(load, '95').from, 115);
  });

  test('goes by the plates and by pounds', () {
    final workouts = [
      _workout(7, [(100, 1)]),
    ];
    final bar = WeightGrid(
      WeightUnit.kg,
      loading: PlateLoading.of(
        BarKind.barbell,
        const PlatesConfig(plates: [20, 10, 5]),
      ),
    );
    // A 20 kg bar with pairs of 5 kg at least: 70 kg, not 75.
    expect(_of(_load(workouts, grid: bar), '78').from, 70);
    // Nothing goes under the empty bar.
    expect(_of(_load(workouts, grid: bar), '10').from, 20);
    const pounds = WeightGrid(WeightUnit.lb);
    final from = _of(_load(workouts, grid: pounds), '75').from;
    expect(WeightUnit.lb.fromKg(from), closeTo(165, 0.01));
  });

  test('counts from the maximum of another exercise', () {
    final workouts = [
      _workout(7, [(140, 1)]),
      _workout(3, [(90, 1)], exercise: 'pause-squat'),
    ];
    const pause = Exercise(id: 'pause-squat', name: 'Pause Squat');
    expect(_load(workouts, exercise: pause)?.max, 140);
    expect(_load(workouts, exercise: pause, of: 'pause-squat')?.max, 90);
  });

  test('says nothing while the maximum is not known', () {
    expect(_load(const []), isNull);
    // Too many reps to tell a maximum from, too long ago, no weight.
    expect(
      _load([
        _workout(7, [(60, 20)]),
      ]),
      isNull,
    );
    expect(
      _load([
        _workout(150, [(120, 1)]),
      ]),
      isNull,
    );
    expect(
      _load([
        _workout(7, [(0, 5)]),
      ]),
      isNull,
    );
  });

  test('says nothing for a bodyweight exercise, logged by added weight', () {
    const pullUp = Exercise(
      id: 'pull-up',
      name: 'Pull-Up',
      equipment: ['bodyweight'],
    );
    final workouts = [
      _workout(7, [(20, 3)], exercise: 'pull-up'),
    ];
    expect(_load(workouts, exercise: pullUp, of: 'pull-up'), isNull);
  });

  test('a new reference counts from the training it was taken on', () {
    final workouts = [
      _workout(40, [(140, 1)]),
      _workout(7, [(100, 1)]),
      _workout(3, [(105, 1)]),
    ];
    final resets = {'squat': _now.subtract(const Duration(days: 6))};
    expect(_load(workouts)?.max, 140);
    expect(_load(workouts, resets: resets)?.max, 105);
  });

  test('an entry nobody could have lifted is no maximum', () {
    final load = _load([
      for (var day = 5; day < 10; day++) _workout(day, [(100, 1)]),
      _workout(3, [(999, 1)]),
    ]);
    expect(load?.max, 100);
  });
}
