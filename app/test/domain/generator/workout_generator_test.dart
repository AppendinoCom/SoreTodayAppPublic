import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/generator/exercise_use.dart';
import 'package:soretoday/domain/generator/workout_focus.dart';
import 'package:soretoday/domain/generator/workout_generator.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/gym/gym_fit.dart';
import 'package:soretoday/domain/library/exercise_library.dart';
import 'package:soretoday/domain/library/exercise_rank.dart';
import 'package:soretoday/domain/library/movement.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/recovery/recovery.dart';

import '../../support/workout_builders.dart';

/// The library the app ships with: the generator is judged on what it
/// really has to choose from.
final List<Exercise> _library = [
  for (final entry in decodeExerciseLibrary(
    File('assets/library/exercises.json').readAsStringSync(),
  ).entries)
    entry.toExercise(),
];

final _commercial = Gym(
  id: 'big',
  name: 'Big',
  equipment: GymPreset.commercial.equipment,
);
final _home = Gym(
  id: 'home',
  name: 'Home',
  equipment: GymPreset.home.equipment,
);
const _park = Gym(id: 'park', name: 'Park');

GeneratedWorkout _generate({
  int minutes = 60,
  WorkoutFocus focus = WorkoutFocus.fullBody,
  Gym? gym,
  RecoveryState? recovery,
  Map<String, ExerciseUse> use = const {},
  int seed = 1,
  bool withRir = false,
  Iterable<Exercise>? exercises,
}) => generateWorkout(
  GeneratorRequest(
    exercises: exercises ?? _library,
    minutes: minutes,
    focus: focus,
    gym: gym ?? _commercial,
    recovery: recovery,
    use: use,
    seed: seed,
    withRir: withRir,
  ),
);

List<String> _ids(GeneratedWorkout workout) => [
  for (final slot in workout.routine.slots) slot.exerciseId,
];

Set<MuscleRegion> _regions(GeneratedWorkout workout) => {
  for (final pick in workout.picks) muscleRegionOf(pick.muscle),
};

void main() {
  test('the same seed gives the same workout, another shuffles it', () {
    final first = _generate(seed: 3);
    final again = _generate(seed: 3);
    expect(again.routine.toJson(), first.routine.toJson());
    final others = {
      for (var seed = 4; seed < 10; seed++) _ids(_generate(seed: seed)).join(),
    };
    expect(others.length, greaterThan(1));
  });

  test('nothing the gym cannot do is ever chosen', () {
    for (final gym in [_home, _park]) {
      for (final focus in WorkoutFocus.values) {
        for (var seed = 0; seed < 4; seed++) {
          final workout = _generate(gym: gym, focus: focus, seed: seed);
          expect(workout.picks, isNotEmpty, reason: '${gym.name} $focus');
          for (final pick in workout.picks) {
            expect(
              gymFitOf(pick.exercise, gym),
              GymFit.possible,
              reason: '${pick.exercise.name} in ${gym.name}',
            );
          }
        }
      }
    }
  });

  test('the workout fits the time it was given', () {
    for (final minutes in [20, 30, 45, 60, 90]) {
      for (final focus in WorkoutFocus.values) {
        final workout = _generate(minutes: minutes, focus: focus);
        expect(workout.minutes, lessThanOrEqualTo(minutes), reason: '$focus');
        expect(
          workout.minutes,
          greaterThan(minutes * 0.75),
          reason: '$focus $minutes',
        );
      }
    }
  });

  test('more time brings more exercises', () {
    final short = _generate(minutes: 30);
    final long = _generate(minutes: 75);
    expect(long.picks.length, greaterThan(short.picks.length));
    expect(long.workSets, greaterThan(short.workSets));
  });

  test('the focus decides which muscles are trained', () {
    final legs = _generate(focus: WorkoutFocus.legs);
    expect(
      _regions(legs).difference({MuscleRegion.legs, MuscleRegion.core}),
      isEmpty,
    );

    final upper = _generate(focus: WorkoutFocus.upper);
    expect(_regions(upper), isNot(contains(MuscleRegion.legs)));
    expect(
      _regions(upper),
      containsAll([MuscleRegion.chest, MuscleRegion.back]),
    );

    final push = _generate(focus: WorkoutFocus.push);
    expect(_regions(push), isNot(contains(MuscleRegion.back)));
    expect(_regions(push), contains(MuscleRegion.chest));

    final pull = _generate(focus: WorkoutFocus.pull);
    expect(_regions(pull), isNot(contains(MuscleRegion.chest)));
    expect(_regions(pull), contains(MuscleRegion.back));

    final full = _generate(focus: WorkoutFocus.fullBody);
    expect(
      _regions(full),
      containsAll([MuscleRegion.legs, MuscleRegion.chest, MuscleRegion.back]),
    );
    expect(full.focus, WorkoutFocus.fullBody);
  });

  test('compound lifts come first and the first one is warmed up', () {
    final workout = _generate(focus: WorkoutFocus.fullBody);
    final compound = [for (final pick in workout.picks) pick.isCompound];
    expect(compound.first, isTrue);
    expect(
      compound.skipWhile((isCompound) => isCompound),
      everyElement(isFalse),
    );
    expect(workout.routine.slots.first.sets.first.type, SetType.warmup);
    for (final slot in workout.routine.slots) {
      final working = slot.sets.where((set) => set.type == SetType.working);
      expect(working.length, inInclusiveRange(2, 4));
      expect(working.first.reps, isNotNull);
    }
  });

  test('no set has a target RIR unless the lifter asks', () {
    final plain = _generate();
    expect(
      [for (final slot in plain.routine.slots) ...slot.sets].map((s) => s.rir),
      everyElement(isNull),
    );
    final asked = _generate(withRir: true);
    for (final slot in asked.routine.slots) {
      for (final set in slot.sets) {
        expect(set.rir, set.type == SetType.warmup ? isNull : isNotNull);
      }
    }
  });

  test('a deleted exercise is never returned', () {
    final first = _generate(focus: WorkoutFocus.push);
    final banned = _ids(first).toSet();
    final catalogue = <Exercise>[
      for (final exercise in _library)
        if (banned.contains(exercise.id))
          Exercise.fromJson({...exercise.toJson(), 'archived': true})
        else
          exercise,
    ];
    for (var seed = 0; seed < 5; seed++) {
      final workout = _generate(
        focus: WorkoutFocus.push,
        seed: seed,
        exercises: catalogue,
      );
      expect(_ids(workout).toSet().intersection(banned), isEmpty);
    }
  });

  test('stretches and cardio are not prescribed', () {
    for (var seed = 0; seed < 6; seed++) {
      for (final pick in _generate(seed: seed, gym: _park).picks) {
        expect(isStrengthExercise(pick.exercise), isTrue);
      }
    }
  });

  test('no exercise is in a workout twice', () {
    for (final focus in WorkoutFocus.values) {
      final ids = _ids(_generate(minutes: 90, focus: focus));
      expect(ids.toSet().length, ids.length, reason: '$focus');
    }
  });

  test('an exercise the lifter knows is preferred', () {
    int timesChosen(String id, Map<String, ExerciseUse> use) => [
      for (var seed = 0; seed < 10; seed++)
        _ids(_generate(focus: WorkoutFocus.push, seed: seed, use: use)),
    ].where((ids) => ids.contains(id)).length;

    // A plain chest press nobody would be given unasked.
    final known = _library.firstWhere(
      (exercise) =>
          movementOf(exercise) == MovementFamily.horizontalPress &&
          exercise.primaryMuscles.contains(Muscle.chest) &&
          stapleScore(exercise) > 0.8 &&
          stapleScore(exercise) < 1.2 &&
          timesChosen(exercise.id, const {}) == 0,
    );
    final use = {
      known.id: ExerciseUse(sessions: 8, lastAt: DateTime(2026, 11)),
    };
    expect(timesChosen(known.id, use), greaterThan(3));
  });

  group('with a training log', () {
    final now = DateTime(2026, 12, 5, 12);
    final byName = {for (final exercise in _library) exercise.name: exercise};
    final catalogue = {for (final exercise in _library) exercise.id: exercise};

    RecoveryState after(List<String> names) => recoveryOf(
      [
        workoutOn(DateTime(2026, 12, 4), {
          for (final name in names)
            byName[name]!.id: [for (var i = 0; i < 6; i++) loggedSet(60, 8)],
        }),
      ],
      exercises: catalogue,
      now: now,
    );

    test('auto picks what is fresh', () {
      final afterLegs = after([
        'Barbell Full Squat',
        'Barbell Romanian Deadlift',
        'Machine Leg Extension',
      ]);
      final workout = _generate(focus: WorkoutFocus.auto, recovery: afterLegs);
      expect(workout.focus, isNot(WorkoutFocus.auto));
      expect(workout.focus, isNot(WorkoutFocus.legs));
      expect(workout.focus, isNot(WorkoutFocus.lower));
      expect(_regions(workout), isNot(contains(MuscleRegion.legs)));
    });

    test('auto without a log is a full body workout', () {
      expect(_generate(focus: WorkoutFocus.auto).focus, WorkoutFocus.fullBody);
    });

    test('a tired muscle gives way within the focus', () {
      final fresh = _generate(focus: WorkoutFocus.upper, minutes: 30);
      final afterChest = after(['Barbell Bench Press', 'Dumbbell Fly']);
      final tired = _generate(
        focus: WorkoutFocus.upper,
        minutes: 30,
        recovery: afterChest,
      );
      expect(muscleRegionOf(fresh.picks.first.muscle), MuscleRegion.chest);
      expect(
        muscleRegionOf(tired.picks.first.muscle),
        isNot(MuscleRegion.chest),
      );
    });
  });

  group('changing the proposal', () {
    test('a slot can be removed', () {
      final workout = _generate();
      final less = workout.withoutSlot(1);
      expect(less.picks.length, workout.picks.length - 1);
      expect(_ids(less), [..._ids(workout)]..removeAt(1));
      expect(less.minutes, lessThan(workout.minutes));
    });

    test('a slot can take another exercise and keeps its sets', () {
      final workout = _generate();
      final curl = _library.firstWhere((e) => e.name == 'Dumbbell Hammer Curl');
      final last = workout.picks.length - 1;
      final swapped = workout.withExercise(last, curl);
      expect(swapped.routine.slots[last].exerciseId, curl.id);
      expect(swapped.routine.slots[last].id, workout.routine.slots[last].id);
      expect(
        swapped.routine.slots[last].sets.length,
        workout.routine.slots[last].sets.length,
      );
      expect(swapped.picks[last].exercise, curl);
    });
  });

  test('exercise use counts sessions and remembers the last one', () {
    final use = exerciseUse([
      workoutOn(DateTime(2026, 12, 1), {
        'a': [loggedSet(10, 5)],
      }),
      workoutOn(DateTime(2026, 12, 3), {
        'a': [loggedSet(10, 5)],
        'b': [loggedSet(10, 5)],
      }),
    ]);
    expect(use['a']!.sessions, 2);
    expect(use['a']!.lastAt, DateTime(2026, 12, 3, 12));
    expect(use['b']!.sessions, 1);
  });
}
