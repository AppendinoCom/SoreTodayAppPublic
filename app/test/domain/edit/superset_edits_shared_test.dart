import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/plan/edit/superset_edit.dart';

import '../../support/shared_sheets.dart';

/// The cases the web's plan editor shares with the app
/// (`fixtures/superset-edits.json`): what each change of a superset makes of
/// a day.
void main() {
  Slot slotOf(Object? json) => Slot.fromJson(json! as Map<String, Object?>);
  final shared = sharedFixture('superset-edits');
  final day = Routine(
    id: 'day',
    name: 'Day',
    slots: [for (final slot in shared['day']! as List<Object?>) slotOf(slot)],
  );

  Routine rounds(String slot, List<Slot> Function(List<Slot>) change) =>
      updateSlots(day, change(supersetOf(day, slot)!.slots));

  Routine moved(String slot, int by) {
    final blocks = slotBlocks(day);
    final from = blocks.indexWhere((b) => b.slots.any((s) => s.id == slot));
    return moveBlock(day, from, from + by);
  }

  Routine changed(Map<String, Object?> change) {
    final slot = change['slot']! as String;
    return switch (change['do']) {
      'moveBlock' => moved(slot, change['by']! as int),
      'moveInSuperset' => moveInSuperset(
        day,
        slot,
        supersetOf(day, slot)!.slots.indexWhere((s) => s.id == slot) +
            (change['by']! as int),
      ),
      'unlink' => unlinkSuperset(day, slot),
      'remove' => removeSuperset(day, slot),
      'takeOut' => takeOutOfSuperset(day, slot),
      'rounds' => rounds(
        slot,
        (m) => setRoundCount(m, change['count']! as int),
      ),
      'removeRound' => rounds(
        slot,
        (m) => removeRound(m, change['index']! as int),
      ),
      'rest' => rounds(slot, (m) => setRoundRest(m, change['seconds'] as int?)),
      'add' => addToSuperset(day, slot, slotOf(change['added'])),
      final other => throw ArgumentError('$other'),
    };
  }

  for (final each in casesOf(shared)) {
    test(each['name']! as String, () {
      final after = changed(each['change']! as Map<String, Object?>);
      expect(
        [for (final slot in after.slots) slot.toJson()],
        [
          for (final slot in each['slots']! as List<Object?>)
            slotOf(slot).toJson(),
        ],
      );
      if (each['superset'] case final String slot) {
        final members = supersetOf(after, slot)!.slots;
        expect(supersetRoundCount(members), each['rounds']);
        expect(supersetRoundRest(members), each['rest']);
      }
    });
  }
}
