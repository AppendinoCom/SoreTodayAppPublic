import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/domain/library/equipment.dart';
import 'package:soretoday/features/exercises/exercise_filter_text.dart';
import 'package:soretoday/features/exercises/exercise_list_logic.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  test('equipment reads as names while two fit, then as a count', () {
    expect(equipmentText(l10n, {}), l10n.libFilterAnyEquipment);
    expect(equipmentText(l10n, {Equipment.dumbbell}), 'Dumbbells');
    // Catalogue order, whatever order they were picked in.
    expect(
      equipmentText(l10n, {Equipment.cable, Equipment.dumbbell}),
      'Dumbbells, Cable',
    );
    expect(
      equipmentText(l10n, {
        Equipment.cable,
        Equipment.dumbbell,
        Equipment.barbell,
      }),
      l10n.libFilterEquipmentCount(3),
    );
  });

  test('muscles read as names while two fit, head to toe, then a count', () {
    expect(muscleText(l10n, {}), 'All muscles');
    expect(muscleText(l10n, {'Biceps'}), 'Biceps');
    expect(muscleText(l10n, {'Triceps', 'Biceps'}), 'Biceps, Triceps');
    expect(muscleText(l10n, {'Quads', 'Chest', 'Biceps'}), '3 muscles');
  });

  test('the summary and the badge count the muscles as one filter', () {
    const filter = ExerciseFilter(
      muscles: {'Biceps', 'Triceps'},
      equipment: {Equipment.dumbbell},
    );
    expect(filterParts(l10n, filter), ['Biceps, Triceps', 'Dumbbells']);
    expect(activeFilterCount(filter), 2);
    expect(clearedFilter(filter).muscles, isEmpty);
  });
}
