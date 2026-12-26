import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/gym/coarse_equipment.dart';
import 'package:soretoday/domain/gym/equipment_catalogue.dart';
import 'package:soretoday/domain/gym/gym_presets.dart';

import '../../support/shared_sheets.dart';

/// The catalogue the API and the web share with the app
/// (`fixtures/equipment-catalogue.json`): the same items by the same names,
/// the same ready-made lists, and the same finds for a search.
void main() {
  final shared = sharedFixture('equipment-catalogue');
  List<String> idsOf(Object? list) => (list! as List<Object?>).cast();

  test('the items', () {
    expect([
      for (final item in equipmentCatalogue)
        {
          'id': item.id,
          'name': item.name,
          'category': item.category.name,
          'weights': item.carriesWeights ? item.weights.name : null,
        },
    ], casesOf(shared, 'items'));
    expect(
      [for (final category in EquipmentCategory.values) category.name],
      [for (final category in casesOf(shared, 'categories')) category['id']],
    );
  });

  test('the ready-made lists', () {
    expect({
      for (final preset in GymPreset.values)
        preset.name: inCatalogueOrder(preset.equipment),
    }, shared['presets']);
  });

  for (final each in casesOf(shared, 'searches')) {
    test('a search for “${each['query']}”', () {
      final found = [
        for (final item in searchCatalogue(each['query']! as String)) item.id,
      ];
      if (each['ids'] case final ids?) {
        expect(found, idsOf(ids));
      } else {
        expect(found, hasLength(each['count']! as int));
      }
    });
  }

  for (final each in casesOf(shared, 'reads')) {
    test('${each['name']}', () {
      expect(
        inCatalogueOrder(gymItemsOf(idsOf(each['stored']))),
        idsOf(each['items']),
      );
    });
  }
}
