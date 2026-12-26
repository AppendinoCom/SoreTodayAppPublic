import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/gym/equipment_catalogue.dart';
import 'package:soretoday/domain/library/equipment.dart';
import 'package:soretoday/features/common/equipment_glyph.dart';
import 'package:soretoday/features/common/equipment_icons/coarse_glyphs.dart';
import 'package:soretoday/features/common/equipment_icons/equipment_glyphs.dart';

void main() {
  group('glyphs', () {
    test('every catalogue icon key has a drawing', () {
      final missing = [
        for (final item in equipmentCatalogue)
          if (!hasGlyph(item.icon)) '${item.id}: ${item.icon}',
      ];
      expect(missing, isEmpty);
    });

    test('an unknown key has no drawing', () {
      expect(hasGlyph('no-such-icon'), isFalse);
    });

    test('a catalogue item draws its icon, not a coarse id it shares', () {
      // The pendulum squat has no drawing of its own; it borrows the hack
      // squat's.
      expect(glyphOf(GymItem.pendulumSquat), same(glyphOf('hack-squat')));
      expect(glyphOf(GymItem.treadmill), isNot(same(glyphOf(null))));
    });

    test('coarse ids keep their drawings', () {
      for (final id in coarseGlyphs.keys) {
        expect(glyphOf(id), same(coarseGlyphs[id]), reason: id);
      }
    });

    test('unknown ids and no id show a dumbbell', () {
      final dumbbell = coarseGlyphs[Equipment.dumbbell];
      expect(glyphOf(null), same(dumbbell));
      expect(glyphOf('no-such-equipment'), same(dumbbell));
    });
  });

  testWidgets('EquipmentGlyph paints every catalogue item', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Wrap(
          children: [
            for (final item in equipmentCatalogue)
              EquipmentGlyph(item.id, color: Colors.black, size: 28),
            for (final id in coarseGlyphs.keys)
              EquipmentGlyph(id, color: Colors.black),
            const EquipmentGlyph(null, color: Colors.black),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      find.byType(EquipmentGlyph),
      findsNWidgets(equipmentCatalogue.length + coarseGlyphs.length + 1),
    );
  });
}
