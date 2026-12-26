import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/plan/edit/slot_patch.dart';
import 'package:soretoday/domain/program_resolver.dart';

import '../../support/shared_sheets.dart';

/// The cases the web's "Edit sets" shares with the app
/// (`fixtures/slot-edits.json`): what an edit of a slot says for today, for
/// later weeks, and what each of them makes of it.
void main() {
  Slot slotOf(Object? json) => Slot.fromJson(json! as Map<String, Object?>);

  for (final each in casesOf(sharedFixture('slot-edits'))) {
    test(each['name']! as String, () {
      final before = slotOf(each['before']), after = slotOf(each['after']);
      expect(slotEditPatch(before, after), each['today']);
      final patch = composeSlotPatches(
        each['earlier'] as Map<String, Object?>?,
        lastingSlotPatch(before, after),
      );
      expect(patch, each['lasting']);
      for (final week in casesOf(each, 'weeks')) {
        expect(
          applySlotPatch(slotOf(week['planned']), patch).toJson(),
          slotOf(week['then']).toJson(),
        );
      }
    });
  }
}
