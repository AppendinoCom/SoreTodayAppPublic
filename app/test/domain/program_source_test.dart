import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/plan/program_source.dart';
import 'package:soretoday/domain/program_file.dart';

import '../support/legacy_export_fixture.dart';

void main() {
  final template = File('test/fixtures/legacy/Custom-Program-Template.json')
      .readAsStringSync();

  test('an export is recognised and left as it is', () {
    final text = jsonEncode(legacyExportFixture);
    final source = readProgramSource(text);
    expect(source, isA<ExportSource>());
    expect((source as ExportSource).text, text);
  });

  test('a v2 program is converted', () {
    final source = readProgramSource(template) as PlanSource;
    expect(source.program.name, isNotEmpty);
    expect(source.program.days, isNotEmpty);
    expect(source.program.exercises, isNotEmpty);
  });

  test('a program file of the current schema is read', () {
    final program = (readProgramSource(template) as PlanSource).program;
    final source = readProgramSource(encodeProgramFile(program)) as PlanSource;
    expect(source.program.id, program.id);
    expect(source.program.days.length, program.days.length);
    expect(source.warnings, isEmpty);
  });

  test('anything else is turned down', () {
    for (final text in ['{"hello": 1}', '[1, 2]', 'not json', '{"days": 3}']) {
      expect(
        () => readProgramSource(text),
        throwsA(isA<NotAProgramFile>()),
        reason: text,
      );
    }
    expect(
      () => readProgramSource('{"days": [{"name": "no id"}]}'),
      throwsA(isA<NotAProgramFile>()),
    );
  });

  test('a bare program is wrapped into an export without history', () {
    final wrapped =
        jsonDecode(asLegacyExport(template)) as Map<String, Object?>;
    expect(wrapped['cycleCount'], 1);
    expect(wrapped['program'], isA<Map<String, Object?>>());
    final export = jsonEncode(legacyExportFixture);
    expect(asLegacyExport(export), export);
  });
}
