import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/gym/equipment_catalogue.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/gym/gym_loads.dart';
import 'package:soretoday/domain/library/equipment.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

Exercise _exercise(String name, List<String> equipment) =>
    Exercise(id: name, name: name, equipment: equipment);

void main() {
  group('gym weights', () {
    test('survive their JSON form', () {
      const weights = GymWeights(
        dumbbells: [2.5, 5, 10],
        kettlebells: [8, 16],
        plates: PlatesConfig(barWeight: 15, plates: [20, 10, 5]),
        stack: WeightStack(min: 2.5, max: 50, step: 2.5),
      );
      expect(GymWeights.fromJson(weights.toJson()), weights);
    });

    test('drop what makes no sense', () {
      final weights = GymWeights.fromJson(const {
        'dumbbells': [10, -2, 'x', 5, 10],
        'kettlebells': 'nope',
        'stack': {'min': 50, 'max': 10, 'step': 5},
      });
      expect(weights.dumbbells, [5, 10]);
      expect(weights.kettlebells, isNull);
      expect(weights.stack, isNull);
      expect(weights.isUnsaid, isFalse);
    });

    test('fall back to the usual weights when unsaid', () {
      const weights = GymWeights.unsaid;
      expect(weights.isUnsaid, isTrue);
      expect(weights.dumbbellsOrUsual.first, 1);
      expect(weights.dumbbellsOrUsual.last, 50);
      expect(weights.kettlebellsOrUsual, contains(16));
      expect(weights.stackOrUsual.weights.first, 5);
      expect(weights.stackOrUsual.weights.last, 100);
      const mine = PlatesConfig(barWeight: 15);
      expect(weights.platesOr(mine), same(mine));
    });

    test('a stack lists its weights', () {
      expect(const WeightStack(min: 5, max: 20, step: 7.5).weights, [
        5,
        12.5,
        20,
      ]);
    });

    test('copies keep each weight once, lightest first', () {
      final weights = GymWeights.unsaid.copyWith(
        dumbbells: () => [20, 5, 5.0004, 10],
      );
      expect(weights.dumbbells, [5, 10, 20]);
      expect(weights.copyWith(dumbbells: () => null).isUnsaid, isTrue);
    });

    test('pound choices are stored in kilograms', () {
      expect(GymWeights.dumbbellChoicesLb.first, closeTo(1.134, 0.001));
    });
  });

  group('the weights an exercise can be loaded with in a gym', () {
    const home = Gym(
      id: 'home',
      name: 'Home',
      equipment: {GymItem.dumbbell, GymItem.kettlebell, GymItem.barbell},
      weights: GymWeights(dumbbells: [5, 7.5, 10, 12.5], kettlebells: [12, 16]),
    );

    test('dumbbells round to the pairs the gym has', () {
      final curl = _exercise('Dumbbell Curl', [Equipment.dumbbell]);
      final steps = weightStepsFor(curl, home)!;
      expect(steps.nearest(11), 10);
      expect(steps.nearest(11.3), 12.5);
      expect(steps.atOrAbove(13), isNull);
      expect(steps.atOrBelow(4), isNull);
    });

    test('kettlebells round to the bells the gym has', () {
      final swing = _exercise('Kettlebell Swing', [Equipment.kettlebell]);
      expect(weightStepsFor(swing, home)!.nearest(15), 16);
    });

    test('a barbell rounds to bar and plates, the gym\'s or the settings', () {
      final row = _exercise('Barbell Bent Over Row', [Equipment.barbell]);
      const settings = PlatesConfig(barWeight: 20, plates: [10, 5]);
      expect(weightStepsFor(row, home, settings: settings)!.nearest(33), 30);
      final ownPlates = home.copyWith(
        weights: const GymWeights(plates: PlatesConfig(plates: [2.5])),
      );
      expect(
        weightStepsFor(row, ownPlates, settings: settings)!.nearest(26),
        25,
      );
    });

    test('a machine rounds to its stack', () {
      const gym = Gym(
        id: 'gym',
        name: 'Gym',
        equipment: {GymItem.legExtension},
        weights: GymWeights(stack: WeightStack(min: 10, max: 100, step: 7)),
      );
      final extension = _exercise('Machine Leg Extension', [Equipment.machine]);
      expect(weightStepsFor(extension, gym)!.nearest(30), 31);
    });

    test('bodyweight exercises are not rounded', () {
      final pushUp = _exercise('Push-Up', [Equipment.bodyweight]);
      expect(weightStepsFor(pushUp, home), isNull);
    });
  });
}
