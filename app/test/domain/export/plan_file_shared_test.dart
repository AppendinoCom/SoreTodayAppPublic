import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/export/plan_file.dart';

/// The plan files the API reads too (`fixtures/plan-files`, ADR 0004): both
/// sides must take in and refuse the same files.
void main() {
  const folder = '../fixtures/plan-files';
  final about = jsonDecode(
    File('$folder/cases.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final cases = (about['cases']! as List<Object?>).cast<Map<String, Object?>>();

  String text(Map<String, Object?> entry) => switch (entry['file']) {
    final String file => File('$folder/$file').readAsStringSync(),
    _ => jsonEncode(entry['document']),
  };

  String? problemOf(String document) {
    try {
      decodePlanFile(document);
      return null;
    } on PlanFormatException catch (error) {
      return switch (error.problem) {
        PlanProblem.notAPlan => 'not_a_plan',
        PlanProblem.isBackup => 'is_backup',
        PlanProblem.newerVersion => 'newer_version',
        PlanProblem.damaged => 'damaged',
      };
    }
  }

  for (final entry in cases) {
    test(entry['name']! as String, () {
      final document = text(entry);
      expect(problemOf(document), entry['problem']);
      final expected = entry['read'];
      if (expected == null) return;
      final plan = decodePlanFile(document);
      expect({
        'kind': plan.kind.name,
        'name': plan.name,
        'programs': [for (final e in plan.programs) e.program.id],
        'routines': [for (final e in plan.routines) e.routine.id],
        'folders': [for (final f in plan.routineFolders) f.id],
        'exercises': [for (final e in plan.exercises) e.id],
      }, expected);
    });
  }

  test('a folder plan written again reads the same', () {
    final plan = decodePlanFile(
      File('$folder/routines-folder.json').readAsStringSync(),
    );
    final again = decodePlanFile(encodePlanFile(plan));
    expect([for (final f in again.routineFolders) f.name], ['Home']);
    expect(
      [for (final r in again.routines) r.folderId],
      [for (final r in plan.routines) r.folderId],
    );
  });
}
