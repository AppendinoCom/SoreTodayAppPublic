import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/progression/progression_rule.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/tips/weight_tips.dart';
import 'package:soretoday/domain/wellness/workout_readiness.dart';
import 'package:soretoday/domain/workout_sheet.dart';
import 'package:soretoday/domain/workout_sheet/sheet_tips.dart';

import 'tips_support.dart';

PlannedSet _set(
  String? percent, {
  String reps = '5',
  num? rir,
  SetType type = SetType.working,
}) => PlannedSet.fromJson({
  if (type != SetType.working) 'type': type.name,
  'reps': reps,
  'rir': ?rir,
  'percent': ?percent,
});

SlotTips _tips(
  List<PlannedSet> plan, {
  double? max = 120,
  ExerciseHistory history = const ExerciseHistory(),
  List<LoggedSet> today = const [],
  WeekEffort week = WeekEffort.none,
  ReadinessEase ease = ReadinessEase.none,
  DateTime? lastTrainedAt,
}) => suggestSets(
  plan: plan,
  grid: kgGrid,
  now: now,
  logged: today,
  history: history,
  week: week,
  ease: ease,
  lastTrainedAt: lastTrainedAt,
  max: max,
);

List<double?> _weights(List<SetTip?> tips) => [
  for (final tip in tips) tip?.weight,
];

/// The tips of the sets of one kind as they stand in the plan.
extension on SlotTips {
  List<SetTip?> get warmups => [
    for (final tip in sets)
      if (tip?.type == SetType.warmup) tip,
  ];

  /// Working sets first, one entry each.
  List<SetTip?> get working => [
    for (var index = 0; index < sets.length; index++)
      of(SetType.working, index),
  ];

  List<SetTip?> get drops => [
    for (final tip in sets)
      if (tip?.type == SetType.drop) tip,
  ];
}

void main() {
  test('a percentage of the maximum is what the set goes at', () {
    final tip = _tips([_set('75')]).working.first!;
    expect(tip.reason, TipReason.percent);
    expect(tip.weight, 90);
    expect(tip.percent?.label, '75');
    expect(tip.oneRepMax, 120);
    expect((tip.repsMin, tip.repsMax), (5, 5));
  });

  test('a range starts at its lower end', () {
    expect(_tips([_set('75-80')]).working.first?.weight, 90);
  });

  test('wins over history, today\'s sets and a break', () {
    final history = lastTime([(100, 12), (100, 12)], daysAgo: 30);
    final tips = _tips(
      [_set('75'), _set('80')],
      history: history,
      today: [logged(0, 90, 12)],
      lastTrainedAt: now.subtract(const Duration(days: 30)),
    );
    expect(_weights(tips.working), [90, 95]);
    expect(tips.working[1]?.reason, TipReason.percent);
  });

  test('is not made lighter by a deload week', () {
    final tips = _tips([_set('60', rir: 4)], week: deloadWeek);
    expect(tips.easyWeek, isNotNull);
    expect(tips.working.first?.weight, 70);
  });

  test('without a maximum there is no tip, whatever history says', () {
    final tips = _tips(
      [_set('75'), _set(null)],
      max: null,
      history: lastTime([(100, 5), (90, 3)]),
    );
    expect(tips.working.first, isNull);
    expect(tips.working.last?.weight, isNotNull);
  });

  test('sets without one go by their own history', () {
    final tips = _tips([
      _set('85', reps: '3'),
      _set(null, reps: '8-10'),
    ], history: lastTime([(100, 3), (80, 8)]));
    expect(tips.working.first?.weight, 100);
    expect(tips.working.last?.reason, isNot(TipReason.percent));
    expect(tips.working.last?.weight, 80);
  });

  test('warm-ups lead up to it, one with its own goes by that', () {
    final plain = _tips([
      _set(null, type: SetType.warmup),
      _set(null, type: SetType.warmup),
      _set('80'),
    ]);
    // Half and seven tenths of 95 kg.
    expect(_weights(plain.warmups), [47.5, 67.5]);
    final planned = _tips([_set('50', type: SetType.warmup), _set('80')]);
    expect(planned.warmups.single?.reason, TipReason.percent);
    expect(planned.warmups.single?.weight, 60);
  });

  test('a set after the last one follows it, or its own percentage', () {
    final tips = _tips([
      _set('80'),
      PlannedSet.fromJson(const {'type': 'drop', 'weightChange': '-20%'}),
      PlannedSet.fromJson(const {'type': 'drop', 'percent': '50'}),
    ]);
    expect(tips.working.first?.weight, 95);
    expect(_weights(tips.drops), [75, 60]);
    expect(tips.drops.last?.reason, TipReason.percent);
  });

  test('a lighter day eases a set without an effort target only', () {
    final tips = _tips([
      _set('75'),
      _set('75', rir: 2),
    ], ease: ReadinessEase.lighter);
    expect(tips.working.first?.reason, TipReason.readinessLighter);
    expect(tips.working.first?.weight, 85);
    expect(tips.working.last?.reason, TipReason.percent);
    expect(tips.working.last?.weight, 90);
    final held = _tips([_set('75')], ease: ReadinessEase.hold);
    expect(held.working.first?.weight, 90);
  });

  test('no progression rule moves an exercise planned by percentages', () {
    final slot = Slot(
      id: 's',
      exerciseId: 'squat',
      sets: [_set('75'), _set('75')],
      progression: ProgressionRule.linear,
    );
    final tips = suggestSlot(
      slot: slot,
      prefs: const AppPrefs(),
      now: now,
      history: lastTime([(100, 5), (100, 5)]),
      max: 120,
    );
    expect(_weights(tips.working), [90, 90]);
    expect(tips.working.first?.rule, isNull);
  });

  group('in a workout', () {
    Workout past(String exercise, num weight) => Workout(
      id: 'past-$exercise',
      startedAt: now.subtract(const Duration(days: 7)),
      completedAt: now.subtract(const Duration(days: 7)),
      exercises: [
        WorkoutExercise(
          exerciseId: exercise,
          sets: [logged(0, weight, 1, daysAgo: 7)],
        ),
      ],
    );

    final slot = Slot(
      id: 's',
      exerciseId: 'pause',
      sets: [_set('75')],
      percentOf: 'squat',
    );

    ExerciseSheet sheetOf(String exerciseId) => buildWorkoutSheets(
      plan: Routine(id: 'd', name: 'Day', slots: [slot]),
      workout: Workout(
        id: 'w',
        startedAt: now,
        exercises: [WorkoutExercise(exerciseId: exerciseId, slotId: 's')],
      ),
    ).single;

    SlotTips tipsOf(ExerciseSheet sheet) => sheetTips(
      sheet,
      exercise: null,
      prefs: const AppPrefs(),
      history: TrainingHistory(
        workouts: [past('squat', 140), past('pause', 100), past('leg', 200)],
      ),
      now: now,
    );

    test('it counts from the exercise the plan names', () {
      final sheet = sheetOf('pause');
      expect(percentMaxIdOf(sheet), 'squat');
      expect(tipsOf(sheet).working.first?.weight, 105);
    });

    test('an exercise done in its place counts from its own', () {
      final sheet = sheetOf('leg');
      expect(percentMaxIdOf(sheet), 'leg');
      expect(tipsOf(sheet).working.first?.weight, 150);
    });
  });
}
