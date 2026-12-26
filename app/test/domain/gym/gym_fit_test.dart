import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/gym/equipment_catalogue.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/gym/gym_fit.dart';
import 'package:soretoday/domain/library/equipment.dart';
import 'package:soretoday/domain/model/exercise.dart';

Exercise _exercise(String name, List<String> equipment) =>
    Exercise(id: name, name: name, equipment: equipment);

const _home = Gym(
  id: 'home',
  name: 'Home',
  equipment: {GymItem.dumbbell, GymItem.adjustableBench, GymItem.pullUpBar},
);

void main() {
  group('whether an exercise can be done in a gym', () {
    test('every need must be met', () {
      final pullUp = _exercise('Pull-Up', [
        Equipment.bodyweight,
        Equipment.pullUpBar,
      ]);
      final weighted = _exercise('Weighted Pull-Up', [
        Equipment.addedWeight,
        Equipment.pullUpBar,
      ]);
      const bar = Gym(id: 'bar', name: 'Bar', equipment: {GymItem.pullUpBar});
      expect(canDoIn(pullUp, bar), isTrue);
      expect(canDoIn(weighted, bar), isFalse);
      expect(missingEquipment(weighted, bar), [GymItem.dipBelt]);
      // A dumbbell between the feet will do.
      expect(canDoIn(weighted, _home), isTrue);
    });

    test('a pec deck exercise needs the pec deck, not any machine', () {
      const legs = Gym(id: 'l', name: 'Legs', equipment: {GymItem.legPress});
      for (final name in ['Reverse Pec Deck', 'Pec Deck (w/ Integrated)']) {
        final deck = _exercise(name, [Equipment.machine]);
        expect(missingEquipment(deck, legs), [GymItem.pecDeck]);
      }
    });

    test('a body is always there, even in a gym with nothing', () {
      const nothing = Gym(id: 'park', name: 'Park');
      final pushUp = _exercise('Push-Up', [Equipment.bodyweight]);
      expect(gymFitOf(pushUp, nothing), GymFit.possible);
      expect(
        canDoIn(_exercise('Curl', [Equipment.dumbbell]), nothing),
        isFalse,
      );
    });

    test('running outdoors needs nothing, so any gym will do', () {
      const nothing = Gym(id: 'park', name: 'Park');
      final run = _exercise('Easy run', const []);
      expect(canDoIn(run, nothing), isTrue);
    });

    test('an exercise that does not say what it needs is possible', () {
      final unknown = _exercise('Mystery Lift', const []);
      expect(gymFitOf(unknown, _home), GymFit.unknown);
      expect(canDoIn(unknown, _home), isTrue);
      expect(missingEquipment(unknown, _home), isEmpty);
    });

    test('without a gym nothing is ruled out', () {
      final squat = _exercise('Barbell Squat', [Equipment.barbell]);
      expect(gymFitOf(squat, null), GymFit.possible);
      expect(canDoIn(squat, null), isTrue);
    });

    test('other alone needs nothing; its name may', () {
      final odd = _exercise('Odd Lift', [Equipment.other]);
      final tire = _exercise('Tire Flip', [Equipment.other]);
      expect(canDoIn(odd, _home), isTrue);
      expect(missingEquipment(tire, _home), [GymItem.tire]);
    });

    test('a free-weight exercise done on a bench needs the bench', () {
      const noBench = Gym(
        id: 'corner',
        name: 'Corner',
        equipment: {GymItem.dumbbell},
      );
      final press = _exercise('Dumbbell Incline Bench Press', [
        Equipment.dumbbell,
      ]);
      final curl = _exercise('Dumbbell Hammer Curl', [Equipment.dumbbell]);
      expect(requiredEquipment(press), {Equipment.dumbbell, Equipment.bench});
      expect(missingEquipment(press, noBench), [Equipment.bench]);
      expect(canDoIn(press, _home), isTrue);
      expect(canDoIn(curl, noBench), isTrue);
    });

    test('an incline press needs a bench that inclines', () {
      const flat = Gym(
        id: 'flat',
        name: 'Flat',
        equipment: {GymItem.dumbbell, GymItem.flatBench},
      );
      final incline = _exercise('Dumbbell Incline Bench Press', [
        Equipment.dumbbell,
      ]);
      final flatPress = _exercise('Dumbbell Bench Press', [Equipment.dumbbell]);
      expect(canDoIn(incline, flat), isFalse);
      expect(canDoIn(flatPress, flat), isTrue);
    });

    test('a barbell squat needs a rack, a deadlift does not', () {
      const garage = Gym(
        id: 'garage',
        name: 'Garage',
        equipment: {GymItem.barbell, GymItem.weightPlates},
      );
      final squat = _exercise('Barbell Full Squat', [Equipment.barbell]);
      final deadlift = _exercise('Barbell Deadlift', [Equipment.barbell]);
      expect(missingEquipment(squat, garage), [GymItem.squatRack]);
      expect(canDoIn(deadlift, garage), isTrue);
      final racked = garage.copyWith(
        equipment: {...garage.equipment, GymItem.powerRack},
      );
      expect(canDoIn(squat, racked), isTrue);
    });

    test('a machine exercise needs that machine, not any machine', () {
      const legDay = Gym(
        id: 'legs',
        name: 'Legs',
        equipment: {GymItem.legPress, GymItem.legExtension},
      );
      final extension = _exercise('Machine Leg Extension', [Equipment.machine]);
      final curl = _exercise('Machine Lying Leg Curl', [Equipment.machine]);
      expect(canDoIn(extension, legDay), isTrue);
      expect(missingEquipment(curl, legDay), [GymItem.lyingLegCurl]);
    });

    test('a cardio machine is placed by its name', () {
      const home = Gym(
        id: 'home',
        name: 'Home',
        equipment: {GymItem.treadmill, GymItem.rowingMachine},
      );
      final treadmill = _exercise('Walking on Incline Treadmill', [
        Equipment.cardioMachine,
      ]);
      final bike = _exercise('Stationary Bike Walk', [Equipment.cardioMachine]);
      expect(canDoIn(treadmill, home), isTrue);
      expect(canDoIn(bike, home), isFalse);
    });

    test('an exercise may list a catalogue item itself', () {
      final row = _exercise('Rowing intervals', [GymItem.rowingMachine]);
      const home = Gym(
        id: 'home',
        name: 'Home',
        equipment: {GymItem.rowingMachine},
      );
      expect(canDoIn(row, home), isTrue);
      expect(canDoIn(row, _home), isFalse);
    });

    test('a gym stored with coarse values still answers', () {
      final old = Gym.fromJson(const {
        'id': 'old',
        'name': 'Old',
        'equipment': ['machine', 'cardio-machine', 'dumbbell', 'bench'],
      });
      expect(
        canDoIn(_exercise('Machine Chest Press', [Equipment.machine]), old),
        isTrue,
      );
      expect(
        canDoIn(
          _exercise('Walking on Incline Treadmill', [Equipment.cardioMachine]),
          old,
        ),
        isTrue,
      );
      expect(
        canDoIn(_exercise('Dumbbell Bench Press', [Equipment.dumbbell]), old),
        isTrue,
      );
    });
  });

  group('a gym', () {
    test('survives its file form, weights and all', () {
      const gym = Gym(
        id: 'g1',
        name: 'Garage',
        equipment: {GymItem.kettlebell, GymItem.barbell, GymItem.treadmill},
        weights: GymWeights(dumbbells: [5, 10], stack: WeightStack(max: 90)),
        note: 'Cold in winter',
      );
      final back = Gym.fromJson(gym.toJson());
      expect((back.id, back.name, back.note), ('g1', 'Garage', gym.note));
      expect(back.equipment, gym.equipment);
      expect(back.weights, gym.weights);
      expect(back.equipmentInOrder, [
        GymItem.barbell,
        GymItem.kettlebell,
        GymItem.treadmill,
      ]);
    });

    test('a gym that said nothing about weights stores none', () {
      const gym = Gym(id: 'g', name: 'G');
      expect(gym.toJson().containsKey('weights'), isFalse);
      expect(Gym.fromJson(gym.toJson()).weights.isUnsaid, isTrue);
    });

    test('forgets equipment the catalogue does not know', () {
      final gym = Gym.fromJson(const {
        'id': 'g',
        'name': 'G',
        'equipment': [
          'barbell',
          'time-machine',
          'bodyweight',
          'outdoor-running',
        ],
      });
      expect(gym.equipment, {GymItem.barbell});
      // A gym saved when running outside was every gym's item.
      expect(gym.has('outdoor-running'), isFalse);
    });

    test('presets go from everything to almost nothing', () {
      final everything = {for (final item in equipmentCatalogue) item.id};
      expect(GymPreset.commercial.equipment, everything);
      expect(GymPreset.home.equipment, contains(GymItem.adjustableDumbbells));
      expect(GymPreset.home.equipment, isNot(contains(GymItem.barbell)));
      expect(GymPreset.hotel.equipment, contains(GymItem.treadmill));
      expect(GymPreset.outdoors.equipment, contains(GymItem.pullUpBar));
      expect(GymPreset.bodyweight.equipment, {GymItem.exerciseMat});
      for (final preset in GymPreset.values) {
        expect(preset.equipment.every(isCatalogueItem), isTrue);
      }
    });
  });
}
