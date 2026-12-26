import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/generator/load_advice.dart';
import 'package:soretoday/domain/generator/session_target.dart';
import 'package:soretoday/domain/generator/workout_focus.dart';
import 'package:soretoday/domain/generator/workout_generator.dart';
import 'package:soretoday/domain/gym/gym_fit.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/rep_target.dart';
import 'package:soretoday/domain/profile/exercise_preference.dart';
import 'package:soretoday/domain/profile/training_profile.dart';
import 'package:soretoday/domain/recovery/recovery.dart';

import 'smart_support.dart';

void main() {
  test('the same seed gives the same workout, another shuffles it', () {
    expect(smart(seed: 5).routine.toJson(), smart(seed: 5).routine.toJson());
    final others = {
      for (var seed = 0; seed < 8; seed++) idsOf(smart(seed: seed)).join(),
    };
    expect(others.length, greaterThan(1));
  });

  test('nothing the gym cannot do is ever chosen', () {
    for (final goal in TrainingGoal.values) {
      for (final choice in [
        const AutoSession(),
        const SplitSession(WorkoutFocus.push),
        const SplitSession(WorkoutFocus.legs),
        const MuscleSession([Muscle.chest, Muscle.lats]),
      ]) {
        final workout = smart(
          gym: home,
          profile: TrainingProfile(goal: goal),
          choice: choice,
        );
        expect(workout.picks, isNotEmpty, reason: '$goal $choice');
        for (final pick in workout.picks) {
          expect(gymFitOf(pick.exercise, home), GymFit.possible);
        }
      }
    }
  });

  test('auto skips the day whose muscles are still tired', () {
    final pushDay = [
      trained(named('Barbell Bench Press').id, 1, [
        for (var i = 0; i < 8; i++) (80, 8),
      ]),
      trained(named('Dumbbell Lateral Raise').id, 1, [
        for (var i = 0; i < 6; i++) (10, 12),
      ]),
    ];
    final recovery = recoveryOf(pushDay, exercises: library, now: now);
    final workout = smart(
      profile: const TrainingProfile(split: SplitPreference.pushPullLegs),
      workouts: pushDay,
      recovery: recovery,
    );
    expect(workout.target.focus, isNot(WorkoutFocus.push));
    expect(workout.target.targets, isNotEmpty);
    expect(
      workout.target.targets.every((t) => t.freshness > 0.5),
      isTrue,
      reason: 'the targets are fresh muscles',
    );
  });

  test('the split decides the days auto chooses among', () {
    final full = smart(profile: const TrainingProfile(daysPerWeek: 3));
    expect(full.target.focus, WorkoutFocus.fullBody);
    final upperLower = smart(profile: const TrainingProfile(daysPerWeek: 4));
    expect(
      upperLower.target.focus,
      isIn([WorkoutFocus.upper, WorkoutFocus.lower]),
    );
  });

  test('hand-picked muscles are what is trained', () {
    final workout = smart(choice: const MuscleSession([Muscle.biceps]));
    expect(workout.target.focus, isNull);
    for (final pick in workout.picks) {
      expect(
        pick.exercise.primaryMuscles.any(
          (m) =>
              muscleMatches(Muscle.biceps, m) ||
              muscleMatches(m, Muscle.biceps),
        ),
        isTrue,
        reason: pick.exercise.name,
      );
    }
  });

  group('the goal decides the sets', () {
    test('strength is heavy with long rests', () {
      final workout = smart(
        profile: const TrainingProfile(goal: TrainingGoal.getStronger),
        choice: const SplitSession(WorkoutFocus.fullBody),
      );
      final first = workout.routine.slots.first.sets.firstWhere(
        (s) => s.type == SetType.working,
      );
      expect(workout.picks.first.isCompound, isTrue);
      expect(first.reps!.max, lessThanOrEqualTo(6));
      expect(first.restSeconds, 180);
    });

    test('fat loss is lighter, brisker and ends with conditioning', () {
      final workout = smart(
        profile: const TrainingProfile(goal: TrainingGoal.loseFat),
        choice: const SplitSession(WorkoutFocus.fullBody),
      );
      final first = workout.routine.slots.first.sets.firstWhere(
        (s) => s.type == SetType.working,
      );
      expect(first.reps!.min, greaterThanOrEqualTo(10));
      expect(first.restSeconds, lessThanOrEqualTo(60));
      expect(workout.conditioning?.minutes, 15);
      expect(workout.hasSupersets, isTrue);
    });

    test('building muscle has no conditioning', () {
      expect(smart().conditioning, isNull);
    });

    test('RIR only on working sets and only when the profile asks', () {
      final plain = smart();
      expect(
        plain.routine.slots.expand((s) => s.sets).map((s) => s.rir),
        everyElement(isNull),
      );
      final asked = smart(profile: const TrainingProfile(prescribeRir: true));
      final sets = asked.routine.slots.expand((s) => s.sets).toList();
      expect(sets.where((s) => s.type == SetType.warmup), isNotEmpty);
      for (final set in sets) {
        expect(set.rir, set.type == SetType.warmup ? isNull : isNotNull);
      }
    });

    test('the first big lift is warmed up, big lifts come first', () {
      final workout = smart(choice: const SplitSession(WorkoutFocus.fullBody));
      expect(workout.routine.slots.first.sets.first.type, SetType.warmup);
      final compound = [for (final p in workout.picks) p.isCompound];
      expect(compound.skipWhile((c) => c), everyElement(isFalse));
    });
  });

  test('the estimate fits the time asked for', () {
    for (final goal in TrainingGoal.values) {
      for (final minutes in [20, 30, 45, 60, 90]) {
        final workout = smart(
          minutes: minutes,
          profile: TrainingProfile(goal: goal),
        );
        expect(
          workout.seconds,
          lessThanOrEqualTo(minutes * 60 + 60),
          reason: '$goal $minutes',
        );
        expect(workout.picks.length, greaterThanOrEqualTo(2));
      }
    }
  });

  test('long rests mean fewer lifts, not lifts with token sets', () {
    for (final minutes in [45, 60]) {
      final strength = smart(
        minutes: minutes,
        profile: const TrainingProfile(goal: TrainingGoal.getStronger),
      );
      final working = [
        for (final slot in strength.routine.slots)
          slot.sets.where((s) => s.type == SetType.working).length,
      ];
      expect(working.take(3), everyElement(3), reason: '$working');
      expect(working.length, lessThan(exerciseCountFor(minutes)));
    }
  });

  test('a short session pairs its small lifts in supersets', () {
    final workout = smart(
      minutes: 30,
      choice: const SplitSession(WorkoutFocus.upper),
    );
    expect(workout.hasSupersets, isTrue);
    for (final (index, slot) in workout.routine.slots.indexed) {
      expect(index == 0 && slot.supersetGroup != null, isFalse);
    }
    expect(smart(minutes: 75).hasSupersets, isFalse);
  });

  group('preferences', () {
    test('an exercise marked never is never picked', () {
      final first = smart(choice: const SplitSession(WorkoutFocus.push));
      var preferences = const ExercisePreferences();
      for (final id in idsOf(first)) {
        preferences = preferences.withPreference(id, ExercisePreference.never);
      }
      for (var seed = 0; seed < 5; seed++) {
        final again = smart(
          choice: const SplitSession(WorkoutFocus.push),
          preferences: preferences,
          seed: seed,
        );
        expect(
          idsOf(again).toSet().intersection(idsOf(first).toSet()),
          isEmpty,
        );
      }
    });

    test('a favourite is picked when it fits', () {
      final favourite = named('Dumbbell Bench Press').id;
      final preferences = const ExercisePreferences().withPreference(
        favourite,
        ExercisePreference.favorite,
      );
      for (var seed = 0; seed < 5; seed++) {
        final workout = smart(
          choice: const SplitSession(WorkoutFocus.push),
          preferences: preferences,
          seed: seed,
        );
        expect(idsOf(workout), contains(favourite));
      }
    });

    test('"less often" makes an exercise rarer', () {
      int count(ExercisePreferences preferences, String id) => [
        for (var seed = 0; seed < 12; seed++)
          if (idsOf(
            smart(
              choice: const SplitSession(WorkoutFocus.push),
              preferences: preferences,
              seed: seed,
            ),
          ).contains(id))
            seed,
      ].length;
      final usual = idsOf(smart(choice: const SplitSession(WorkoutFocus.push)));
      final id = usual.first;
      final before = count(const ExercisePreferences(), id);
      final after = count(
        const ExercisePreferences().withPreference(id, ExercisePreference.less),
        id,
      );
      expect(after, lessThan(before));
    });

    test('high variety avoids what was done two days ago, low keeps it', () {
      final bench = named('Barbell Bench Press').id;
      final log = [
        trained(bench, 2, [(80, 8), (80, 8), (80, 8)]),
        trained(bench, 9, [(80, 8), (80, 8), (80, 8)]),
        trained(bench, 16, [(80, 8), (80, 8), (80, 8)]),
      ];
      int picked(ExerciseVariety variety) => [
        for (var seed = 0; seed < 8; seed++)
          if (idsOf(
            smart(
              choice: const SplitSession(WorkoutFocus.push),
              profile: TrainingProfile(variety: variety),
              workouts: log,
              seed: seed,
            ),
          ).contains(bench))
            seed,
      ].length;
      expect(
        picked(ExerciseVariety.low),
        greaterThan(picked(ExerciseVariety.high)),
      );
    });
  });

  group('weights come from the log', () {
    final bench = named('Barbell Bench Press');

    test('a lift done lately follows its progression', () {
      final workout = smart(
        choice: const MuscleSession([Muscle.chest]),
        preferences: const ExercisePreferences().withPreference(
          bench.id,
          ExercisePreference.favorite,
        ),
        profile: const TrainingProfile(variety: ExerciseVariety.low),
        workouts: [
          trained(bench.id, 3, [(100, 8), (100, 8), (100, 8)]),
        ],
      );
      final index = idsOf(workout).indexOf(bench.id);
      expect(index, isNot(-1));
      final load = workout.picks[index].load!;
      expect(load.source, LoadSource.progression);
      expect(load.kilograms, 100);
    });

    test('a new rep range is worked out from the estimated max', () {
      final advisor = LoadAdvisor(
        workouts: [
          trained(bench.id, 3, [(120, 4), (120, 4)]),
        ],
        exercises: library,
        now: now,
      );
      final load = advisor.suggest(bench, const [
        PlannedSet(reps: RepTarget.range(12, 15)),
      ])!;
      expect(load.source, LoadSource.estimatedMax);
      expect(load.kilograms, lessThan(100));
      expect(load.kilograms % 2.5, 0);
    });

    test('a lift never done starts with the empty bar', () {
      final advisor = LoadAdvisor(
        workouts: const [],
        exercises: library,
        now: now,
      );
      final load = advisor.suggest(bench, const [
        PlannedSet(reps: RepTarget.range(6, 10)),
      ])!;
      expect(load.source, LoadSource.starter);
      expect(load.kilograms, 20);
    });

    test('a like lift the lifter knows gives a start', () {
      final incline = named('Barbell Incline Bench Press');
      final advisor = LoadAdvisor(
        workouts: [
          trained(bench.id, 5, [(100, 8)]),
        ],
        exercises: library,
        now: now,
      );
      final load = advisor.suggest(incline, const [
        PlannedSet(reps: RepTarget.range(6, 10)),
      ])!;
      expect(load.source, LoadSource.related);
      expect(load.kilograms, inExclusiveRange(40, 100));
    });

    test('a bodyweight lift gets no weight', () {
      final push = named('Decline Push-Up');
      final advisor = LoadAdvisor(
        workouts: const [],
        exercises: library,
        now: now,
      );
      expect(
        advisor.suggest(push, const [PlannedSet(reps: RepTarget.range(8, 15))]),
        isNull,
      );
    });
  });
}
