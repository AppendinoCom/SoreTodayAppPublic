import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/legacy/legacy_program_importer.dart';
import 'package:soretoday/domain/program_file.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/program_resolver.dart';

import 'legacy_views.dart';

/// Real SoreToday v2 programs. Every week and day of the converted program
/// must prescribe exactly what the original file did.
final _fixtures = ['Custom-Program-Template.json'];

void main() {
  for (final fixture in _fixtures) {
    group(fixture, () {
      final source = File('test/fixtures/legacy/$fixture').readAsStringSync();
      final legacy = jsonDecode(source) as Map<String, Object?>;
      final imported = importLegacyProgram(legacy);
      final written = encodeProgramFile(imported.program);
      // Read back from the file form, so the format itself is covered.
      final program = decodeProgramFile(written);

      test('every week and day resolves to the original prescription', () {
        expectSamePrescription(program, legacy);
      });

      test('is much smaller than the original', () {
        final ratio = source.length / written.length;
        printOnFailure('$fixture: ${source.length} -> ${written.length}');
        expect(ratio, greaterThan(_minimumRatio[fixture]!));
      });

      test('schedule points at existing days', () {
        final dayIds = {for (final day in program.days) day.id};
        for (final entry in program.schedule) {
          if (entry.dayId != null) expect(dayIds, contains(entry.dayId));
        }
      });
    });
  }
}

/// Resolves every week and day of [program] and compares it, exercise by
/// exercise, with the v2 program [legacy].
void expectSamePrescription(Program program, Map<String, Object?> legacy) {
  final weeks = (legacy['weeks']! as Map<String, Object?>).values
      .cast<Map<String, Object?>>()
      .toList();
  expect(program.weeks, hasLength(weeks.length));
  var compared = 0;
  for (final (weekIndex, week) in weeks.indexed) {
    final days = [
      for (final entry in week.entries)
        if (entry.value is List<Object?>) entry,
    ];
    expect(program.weeks[weekIndex].label, week['subtitle']);
    expect(program.weeks[weekIndex].note, week['notes']);
    for (final (dayIndex, day) in days.indexed) {
      final resolved = resolveProgramDay(
        program,
        weekIndex + 1,
        program.days[dayIndex].id,
      );
      final where = 'week ${weekIndex + 1}, ${day.key}';
      expect(resolved.name, day.key, reason: where);
      final entries = (day.value! as List<Object?>)
          .cast<Map<String, Object?>>();
      expect(
        [for (final slot in resolved.slots) resolvedView(program, slot)],
        [for (final entry in entries) legacyView(entry)],
        reason: where,
      );
      compared += entries.length;
    }
  }
  expect(compared, greaterThan(0));
}

/// Lower bounds, well under what the conversion reaches today.
const _minimumRatio = {
  'Min-Max-Custom.json': 6.0,
  'Pure-Bodybulding.json': 5.5,
  'essenstials-program-3x.json': 2.0,
  'Custom-Program-Template.json': 1.0,
};
