import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/generator/workout_generator.dart';
import 'package:soretoday/domain/gym/equipment_catalogue.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/gym/gym_loads.dart';
import 'package:soretoday/domain/gym/kettlebell_pairs.dart';
import 'package:soretoday/domain/library/equipment.dart';
import 'package:soretoday/domain/model/exercise.dart';

Exercise _kb(String name, {ExerciseSource source = ExerciseSource.library}) =>
    Exercise(
      id: name,
      name: name,
      equipment: const [Equipment.kettlebell],
      source: source,
    );

Gym _gym(GymWeights weights) => Gym(
  id: 'g',
  name: 'Home',
  equipment: const {GymItem.kettlebell},
  weights: weights,
);

/// 8 kg × 2, 12 kg × 1, 16 kg × 2, 24 kg × 1.
final _mine = GymWeights(
  kettlebells: [8, 12, 16, 24],
  kettlebellCounts: {8: 2, 16: 2},
);

void main() {
  group('kettlebell counts', () {
    test('survive their JSON form, only counts above one stored', () {
      final json = _mine.toJson();
      expect(json['kettlebellCounts'], [
        {'kg': 8.0, 'count': 2},
        {'kg': 16.0, 'count': 2},
      ]);
      expect(GymWeights.fromJson(json), _mine);
      final ones = GymWeights.unsaid.copyWith(
        kettlebells: () => [8],
        kettlebellCounts: () => {8: 1},
      );
      expect(ones.kettlebellCounts, isEmpty);
      expect(ones.toJson()['kettlebellCounts'], isEmpty);
    });

    test('drop counts that make no sense', () {
      final weights = GymWeights.fromJson(const {
        'kettlebells': [8, 16],
        'kettlebellCounts': [
          {'kg': 8, 'count': 3},
          {'kg': -1, 'count': 2},
          {'kg': 16, 'count': 'two'},
          'x',
        ],
      });
      expect(weights.kettlebellCounts, {8.0: 3});
      expect(weights.kettlebellCount(8), 3);
      expect(weights.kettlebellCount(16), 1);
    });

    test('a gym stored before counts is not limited by them', () {
      final weights = GymWeights.fromJson(const {
        'kettlebells': [8, 16],
      });
      expect(weights.kettlebellCounts, isNull);
      expect(weights.kettlebellsWith(2), isNull);
      expect(_mine.kettlebellsWith(2), [8, 16]);
      expect(_mine.kettlebellsWith(1), [8, 12, 16, 24]);
    });
  });

  group('two kettlebells', () {
    test('are read from the name', () {
      for (final name in [
        'Kettlebell Double Push Press',
        'Kettlebell Alternating Press',
        'Kettlebell Seesaw Press',
        'Kettlebell Alternating Renegade Row',
        'Kettlebell Arnold Press',
        'Kettlebell Two Arm Military Press',
        'Kettlebell Two Arm Row',
        'Kettlebell Seated Press',
        'Front squat with two kettlebells',
      ]) {
        expect(holdsTwoKettlebells(_kb(name)), isTrue, reason: name);
      }
      for (final name in [
        'Kettlebell Swing',
        'Kettlebell Goblet Squat',
        'Kettlebell Two Arm Clean',
        'Kettlebell One Arm Row',
        'Kettlebell Turkish Get Up (Squat Style)',
      ]) {
        expect(holdsTwoKettlebells(_kb(name)), isFalse, reason: name);
      }
      const dumbbells = Exercise(
        id: 'd',
        name: 'Double dumbbell press',
        equipment: [Equipment.dumbbell],
      );
      expect(holdsTwoKettlebells(dumbbells), isFalse);
    });
  });

  group('kettlebell weights for an exercise', () {
    test('one bell may use every weight the gym has', () {
      final steps = weightStepsFor(_kb('Kettlebell Swing'), _gym(_mine))!;
      expect(steps.isStated, isTrue);
      expect(steps.nearest(13), 12);
      expect(steps.nearest(23), 24);
    });

    test('two bells use only weights there are two of', () {
      final steps = weightStepsFor(
        _kb('Kettlebell Double Push Press'),
        _gym(_mine),
      )!;
      expect((steps as ListedWeights).weights, [8, 16]);
      expect(steps.nearest(13), 16);
      expect(steps.nearest(22), 16);
    });

    test('a custom exercise goes the same way as a catalogue one', () {
      final custom = _kb(
        'My double KB front squat',
        source: ExerciseSource.own,
      );
      final steps = weightStepsFor(custom, _gym(_mine))! as ListedWeights;
      expect(steps.weights, [8, 16]);
    });

    test('ticked but no weights is unknown, not none', () {
      final gym = _gym(GymWeights.unsaid);
      for (final name in ['Kettlebell Swing', 'Kettlebell Double Jerk']) {
        final steps = weightStepsFor(_kb(name), gym)!;
        expect(steps.isStated, isFalse, reason: name);
        expect(steps.nearest(16), 16, reason: name);
        expect(hasKettlebellsFor(_kb(name), gym), isTrue, reason: name);
      }
    });

    test('weights without counts do not hold a pair back', () {
      final gym = _gym(const GymWeights(kettlebells: [8, 12]));
      final steps =
          weightStepsFor(_kb('Kettlebell Double Jerk'), gym)! as ListedWeights;
      expect(steps.weights, [8, 12]);
    });

    test('no weight twice: the bells there are, but Smart leaves it out', () {
      final gym = _gym(
        GymWeights(kettlebells: const [8, 12], kettlebellCounts: const {}),
      );
      final pair = _kb('Kettlebell Double Jerk');
      final steps = weightStepsFor(pair, gym)! as ListedWeights;
      expect(steps.weights, [8, 12]);
      expect(hasKettlebellsFor(pair, gym), isFalse);
      expect(hasKettlebellsFor(_kb('Kettlebell Swing'), gym), isTrue);
    });
  });

  test('Smart leaves out a two-bell exercise the gym has no pair for', () {
    final exercises = [
      for (final name in ['Kettlebell Double Front Squat', 'Kettlebell Swing'])
        Exercise(
          id: name,
          name: name,
          equipment: const [Equipment.kettlebell],
          primaryMuscles: const ['quads'],
        ),
    ];
    GeneratedWorkout build(GymWeights weights) => generateWorkout(
      GeneratorRequest(
        exercises: exercises,
        gym: _gym(weights),
        minutes: 30,
        seed: 1,
      ),
    );
    final singles = build(
      GymWeights(kettlebells: const [16, 24], kettlebellCounts: const {}),
    );
    final ids = [for (final slot in singles.routine.slots) slot.exerciseId];
    expect(ids, contains('Kettlebell Swing'));
    expect(ids, isNot(contains('Kettlebell Double Front Squat')));
  });
}
