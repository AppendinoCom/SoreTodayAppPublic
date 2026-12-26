import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/legacy/legacy_program_importer.dart';

/// The cases the API's converter is held to as well
/// (`api/src/features/sharing/legacy-program.shared.test.ts`).
void main() {
  final fixture = jsonDecode(
    File('../fixtures/legacy-program.json').readAsStringSync(),
  ) as Map<String, Object?>;
  for (final entry
      in (fixture['cases']! as List<Object?>).cast<Map<String, Object?>>()) {
    test(entry['name']! as String, () {
      final imported = importLegacyProgram(
        entry['legacy']! as Map<String, Object?>,
      );
      final written = jsonDecode(jsonEncode(imported.program.toJson())) as Map;
      expect(written..remove('schema'), entry['program']);
      expect(imported.warnings, unorderedEquals(entry['warnings']! as List));
    });
  }
}
