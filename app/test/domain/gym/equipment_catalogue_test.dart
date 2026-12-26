import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/gym/coarse_equipment.dart';
import 'package:soretoday/domain/gym/equipment_catalogue.dart';
import 'package:soretoday/domain/library/equipment.dart';

void main() {
  group('the catalogue', () {
    test('has about a hundred items with unique ids in every category', () {
      final ids = [for (final item in equipmentCatalogue) item.id];
      expect(ids.length, inInclusiveRange(80, 110));
      expect(ids.toSet().length, ids.length);
      for (final category in EquipmentCategory.values) {
        expect(itemsOf(category), isNotEmpty, reason: category.name);
      }
      for (final item in equipmentCatalogue) {
        expect(item.id, matches(RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$')));
        expect(item.name.trim(), isNotEmpty);
        expect(item.icon, isNotEmpty);
      }
    });

    test('is grouped: categories follow each other in order', () {
      final order = [for (final item in equipmentCatalogue) item.category];
      final seen = <EquipmentCategory>[];
      for (final category in order) {
        if (seen.isEmpty || seen.last != category) seen.add(category);
      }
      expect(seen, EquipmentCategory.values);
    });

    test('names the cardio machines a home gym has', () {
      for (final id in [
        GymItem.treadmill,
        GymItem.rowingMachine,
        GymItem.stationaryBike,
        GymItem.elliptical,
        GymItem.skiErg,
        GymItem.airBike,
      ]) {
        expect(catalogueItem(id)?.category, EquipmentCategory.cardio);
      }
      // Running outside needs no gym: it is no gym's equipment.
      expect(isCatalogueItem('outdoor-running'), isFalse);
    });

    test('says which items carry weights', () {
      expect(catalogueItem(GymItem.dumbbell)!.weights, WeightKind.dumbbells);
      expect(
        catalogueItem(GymItem.kettlebell)!.weights,
        WeightKind.kettlebells,
      );
      expect(catalogueItem(GymItem.barbell)!.weights, WeightKind.plates);
      expect(catalogueItem(GymItem.latPulldown)!.weights, WeightKind.stack);
      expect(catalogueItem(GymItem.treadmill)!.carriesWeights, isFalse);
    });

    test('is searched by name, words in any order', () {
      expect(searchCatalogue('leg curl').map((i) => i.id), [
        GymItem.seatedLegCurl,
        GymItem.lyingLegCurl,
        GymItem.standingLegCurl,
      ]);
      expect(searchCatalogue('BIKE AIR').single.id, GymItem.airBike);
      expect(searchCatalogue('  '), equipmentCatalogue);
      expect(searchCatalogue('cardio'), itemsOf(EquipmentCategory.cardio));
    });

    test('lists ids in its own order and drops the unknown', () {
      expect(inCatalogueOrder([GymItem.treadmill, 'nope', GymItem.barbell]), [
        GymItem.barbell,
        GymItem.treadmill,
      ]);
    });
  });

  group('the coarse vocabulary', () {
    test('every coarse value but a body and other stands for items', () {
      for (final id in Equipment.all) {
        if (id == Equipment.bodyweight || id == Equipment.other) continue;
        final items = coarseNeedItems[id];
        expect(items, isNotNull, reason: id);
        expect(items!.every(isCatalogueItem), isTrue, reason: id);
      }
    });

    test('values that are items keep their id', () {
      for (final id in [
        Equipment.barbell,
        Equipment.dumbbell,
        Equipment.kettlebell,
        Equipment.ezBar,
        Equipment.trapBar,
        Equipment.smithMachine,
        Equipment.pullUpBar,
        Equipment.dipStation,
        Equipment.stabilityBall,
        Equipment.medicineBall,
        Equipment.bosu,
        Equipment.foamRoller,
        Equipment.abWheel,
      ]) {
        expect(isCatalogueItem(id), isTrue, reason: id);
        expect(coarseNeedItems[id], contains(id), reason: id);
      }
      expect(coarseGroups, {
        Equipment.cable,
        Equipment.machine,
        Equipment.sledMachine,
        Equipment.band,
        Equipment.bench,
        Equipment.addedWeight,
        Equipment.rope,
        Equipment.cardioMachine,
      });
    });

    test('a stored coarse group is read as the items it stands for', () {
      final items = gymItemsOf([
        Equipment.cardioMachine,
        Equipment.bench,
        Equipment.dumbbell,
        'nonsense',
        'outdoor-running',
      ]);
      expect(items, {
        GymItem.treadmill,
        GymItem.stationaryBike,
        GymItem.elliptical,
        GymItem.rowingMachine,
        GymItem.flatBench,
        GymItem.adjustableBench,
        GymItem.dumbbell,
      });
    });

    test('a barbell of before the catalogue came with plates and a rack', () {
      expect(migrateGymEquipment([Equipment.barbell]), {
        GymItem.barbell,
        GymItem.weightPlates,
        GymItem.squatRack,
      });
      // Read today, a barbell is just a barbell.
      expect(gymItemsOf([Equipment.barbell]), {GymItem.barbell});
      expect(migrateGymEquipment([GymItem.treadmill]), {GymItem.treadmill});
    });
  });
}
