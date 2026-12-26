import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/slot_change.dart';
import 'package:soretoday/domain/program_resolver.dart';

import '../../support/shared_sheets.dart';

/// The cases the API reads too (`fixtures/percent-edits.json`).
void main() {
  final shared = sharedFixture('percent-edits');
  final program = Program.fromJson(shared['program']! as Map<String, Object?>);

  Map<String, Object?> planOf(
    List<SlotChange> changes,
    int week,
    String slotId,
  ) {
    final day = resolveRunDay(
      program,
      changes,
      cycle: 1,
      weekNumber: week,
      dayId: 'd',
    );
    final slot = day.slots.firstWhere((slot) => slot.id == slotId);
    return {
      'maxOf': slot.maxExerciseId,
      'sets': [
        for (final set in slot.sets)
          [set.type.name, set.reps?.label, set.percent?.label],
      ],
    };
  }

  group('what a lasting change leaves of the percentages', () {
    for (final c in casesOf(shared)) {
      test(c['name']! as String, () {
        final slotId = c['slot']! as String;
        final changes = [
          if (c['patch'] case final Map<String, Object?> patch)
            SlotChange(
              slotId: slotId,
              cycle: 1,
              weekNumber: 1,
              dayId: 'd',
              patch: patch,
            ),
        ];
        final weeks = c['weeks']! as List<Object?>;
        expect([
          for (var week = 1; week <= weeks.length; week++)
            planOf(changes, week, slotId),
        ], weeks);
      });
    }
  });
}
