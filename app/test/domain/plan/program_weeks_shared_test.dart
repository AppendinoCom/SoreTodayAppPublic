import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/slot_change.dart';
import 'package:soretoday/domain/plan/edit/program_edit.dart';
import 'package:soretoday/features/program/editor/edit_session.dart';

/// The cases the API and the web editor read too
/// (`fixtures/program-weeks.json`).
void main() {
  final shared = jsonDecode(
    File('../fixtures/program-weeks.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final program = Program.fromJson(shared['program']! as Map<String, Object?>);
  final cycle = shared['cycle']! as int;

  EditSession session({int lastTrainedWeek = 0, Set<String> days = const {}}) =>
      EditSession(
        saved: program,
        savedChanges: const [],
        program: program,
        changes: const [],
        cycle: cycle,
        isActive: true,
        lastTrainedWeek: lastTrainedWeek,
        trainedDayIds: days,
      );

  group('edits of the weeks of a program', () {
    for (final raw in shared['trained']! as List<Object?>) {
      final c = raw! as Map<String, Object?>;
      test(c['name']! as String, () {
        final edit = session(lastTrainedWeek: c['lastTrainedWeek']! as int);
        final weeks = [for (var i = 1; i <= edit.weekCount; i++) i];
        expect(weeks.where(edit.canRemoveWeek), c['remove']);
        expect(weeks.where(edit.canDuplicateWeek), c['duplicate']);
      });
    }

    test('keeps a day that was trained', () {
      final c = shared['trainedDays']! as Map<String, Object?>;
      final edit = session(
        days: (c['dayIds']! as List<Object?>).cast<String>().toSet(),
      );
      expect(
        program.days.map((day) => day.id).where(edit.canRemoveDay),
        c['remove'],
      );
    });

    for (final raw in shared['edits']! as List<Object?>) {
      final c = raw! as Map<String, Object?>;
      test(c['name']! as String, () {
        var edited = program;
        var swaps = [
          for (final swap
              in (c['swaps']! as List<Object?>).cast<List<Object?>>())
            SlotChange(
              slotId: swap[0]! as String,
              cycle: swap[1]! as int,
              weekNumber: swap[2]! as int,
              dayId: 'd1',
              patch: const {'exercise': 'dip'},
            ),
        ];
        for (final step
            in (c['edits']! as List<Object?>).cast<Map<String, Object?>>()) {
          final copied = step['duplicate'] as int?;
          final week = copied ?? step['remove']! as int;
          edited = copied == null
              ? removeWeek(edited, week)
              : duplicateWeek(edited, week);
          swaps = shiftSwaps(
            swaps,
            cycle: cycle,
            fromWeek: week + 1,
            by: copied == null ? -1 : 1,
          );
        }
        expect(
          [for (final week in edited.weeks) week.label],
          [
            for (final from in (c['weeksFrom']! as List<Object?>).cast<int>())
              program.weeks[from - 1].label,
          ],
        );
        expect([
          for (final swap in swaps) [swap.slotId, swap.cycle, swap.weekNumber],
        ], c['after']);
      });
    }
  });
}
