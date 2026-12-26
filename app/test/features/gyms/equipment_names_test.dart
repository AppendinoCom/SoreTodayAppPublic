import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_catalogue.dart';
import 'package:soretoday/domain/cardio/cardio_equipment.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/gym/equipment_catalogue.dart';
import 'package:soretoday/features/cardio/cardio.dart' show modalityLabel;
import 'package:soretoday/l10n/generated/app_localizations.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  String nameOf(String id) => catalogueItem(id)!.name;

  test('a cardio machine has the name of its catalogue item', () {
    for (final MapEntry(key: modality, value: items)
        in cardioEquipmentKeys.entries) {
      // Swimming is the activity; the pool is the place it is done.
      if (modality == CardioModality.swim) continue;
      expect(
        modalityLabel(l10n, modality).toLowerCase(),
        nameOf(items.first).toLowerCase(),
        reason: modality.name,
      );
    }
  });

  test('the rowing ergometer has one name, the strength machine another', () {
    expect(modalityLabel(l10n, CardioModality.rowing), 'Rowing machine');
    expect(nameOf(GymItem.rowingMachine), 'Rowing machine');
    expect(nameOf(GymItem.rowMachine), 'Chest-supported row machine');
    expect(
      catalogueItem(GymItem.rowingMachine)!.icon,
      isNot(catalogueItem(GymItem.rowMachine)!.icon),
    );
    expect(
      cardioLibraryEntries
          .where((exercise) => exercise.id == 'cardio-rowing')
          .single
          .name
          .toLowerCase(),
      'rowing machine',
    );
  });

  test('the arm ergometer is not mistaken for the air bike', () {
    expect(nameOf(GymItem.armErgometer), 'Arm ergometer');
    expect(nameOf(GymItem.airBike), 'Air bike');
  });

  test('no two items of the catalogue share a name', () {
    final names = [
      for (final item in equipmentCatalogue) item.name.toLowerCase(),
    ];
    expect(names.toSet(), hasLength(names.length));
  });

  test('the old and everyday names still find an item', () {
    List<String> found(String query) => [
      for (final item in searchCatalogue(query)) item.id,
    ];
    expect(found('rower'), [GymItem.rowingMachine]);
    expect(found('arm bike'), [GymItem.armErgometer]);
    expect(found('row machine'), contains(GymItem.rowMachine));
  });
}
