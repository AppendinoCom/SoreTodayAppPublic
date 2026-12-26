import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/gym/equipment_catalogue.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/features/gyms/gym_editor_logic.dart';
import 'package:soretoday/features/gyms/gym_weights_logic.dart';

void main() {
  group('a gym draft', () {
    test('ticks and unticks every item; none is locked on', () {
      final draft = const GymDraft()
          .toggled(GymItem.treadmill)
          .toggled(GymItem.rowingMachine)
          .toggled(GymItem.treadmill);
      expect(draft.equipment, {GymItem.rowingMachine});
      for (final item in equipmentCatalogue) {
        final on = const GymDraft().toggled(item.id);
        expect(on.has(item.id), isTrue, reason: item.id);
        expect(on.toggled(item.id).has(item.id), isFalse, reason: item.id);
      }
    });

    test('ticks a whole category and clears it', () {
      final all = const GymDraft().withCategory(
        EquipmentCategory.cardio,
        on: true,
      );
      expect(all.hasAllOf(EquipmentCategory.cardio), isTrue);
      expect(all.equipment, isNot(contains('outdoor-running')));
      final none = all.withCategory(EquipmentCategory.cardio, on: false);
      expect(none.equipment, isEmpty);
      expect(none.selectedIn(EquipmentCategory.cardio), 0);
    });

    test('a preset replaces the items and keeps the weights', () {
      const weights = GymWeights(dumbbells: [5]);
      final draft = const GymDraft(
        equipment: {GymItem.sled},
        weights: weights,
      ).withPreset(GymPreset.hotel);
      expect(draft.equipment, GymPreset.hotel.equipment);
      expect(draft.weights, weights);
    });

    test('knows the kinds of weights its items carry', () {
      final draft = const GymDraft(
        equipment: {
          GymItem.legExtension,
          GymItem.dumbbell,
          GymItem.treadmill,
          GymItem.barbell,
        },
      );
      expect(draft.weightKinds, [
        WeightKind.dumbbells,
        WeightKind.plates,
        WeightKind.stack,
      ]);
    });

    test('a search shows only matching categories', () {
      final shown = GymDraft.shown('bike');
      expect(shown.keys, [EquipmentCategory.cardio]);
      expect(shown.values.single.map((i) => i.id), contains(GymItem.airBike));
      expect(GymDraft.shown('').length, EquipmentCategory.values.length);
      expect(GymDraft.shown('zzz'), isEmpty);
      // In another language an item is found by both of its names.
      for (final query in ['hantelbank', 'flat bench']) {
        final found = GymDraft.shown(
          query,
          nameOf: (item) => item.id == GymItem.flatBench ? 'Hantelbank' : null,
        );
        expect(found.values.expand((items) => items).map((i) => i.id), [
          GymItem.flatBench,
        ]);
      }
    });

    test('goes into a gym as it is', () {
      const gym = Gym(id: 'g', name: 'G');
      final saved = const GymDraft(equipment: {GymItem.treadmill}).applyTo(gym);
      expect(saved.equipment, {GymItem.treadmill});
    });
  });

  group('weights in the editor', () {
    test('the first tick starts from the usual set', () {
      final weights = toggledWeight(
        GymWeights.unsaid,
        WeightKind.dumbbells,
        50,
      );
      expect(weights.dumbbells, isNot(contains(50)));
      expect(weights.dumbbells!.length, GymWeights.usualDumbbells.length - 1);
      final again = toggledWeight(weights, WeightKind.dumbbells, 50);
      expect(again.dumbbells, contains(50));
      expect(usualWeights(again, WeightKind.dumbbells).isUnsaid, isTrue);
    });

    test('choices follow the unit', () {
      final kg = weightChoices(WeightKind.dumbbells, WeightUnit.kg);
      final lb = weightChoices(WeightKind.dumbbells, WeightUnit.lb);
      expect(kg.first, 1);
      expect(WeightUnit.lb.fromKg(lb[1]), 5);
    });
  });
}
