import 'dart:convert';

import '../legacy/legacy_program_importer.dart';
import '../model/program.dart';

/// What a file the lifter picked turned out to hold.
sealed class ProgramSource {
  const ProgramSource();
}

/// A SoreToday v2 export: a program with its training log, notes and cycle.
class ExportSource extends ProgramSource {
  const ExportSource(this.text);

  /// The file as it is; the export importer reads it.
  final String text;
}

/// A program on its own, without any history.
class PlanSource extends ProgramSource {
  const PlanSource(this.program, {this.warnings = const []});

  final Program program;

  /// What a conversion from the v2 format could not carry over one to one.
  final List<String> warnings;
}

/// Thrown for a file that holds neither a program nor an export.
class NotAProgramFile implements Exception {
  const NotAProgramFile();
}

/// Tells an export, a v2 program and a program file of the current schema
/// apart and reads the latter two.
ProgramSource readProgramSource(String text) {
  try {
    final Object? json = jsonDecode(text);
    if (json is! Map<String, Object?>) throw const NotAProgramFile();
    if (json['program'] is Map) return ExportSource(text);
    if (json['days'] is List) return PlanSource(Program.fromJson(json));
    if (json['weeks'] is Map) {
      final imported = importLegacyProgram(json);
      return PlanSource(imported.program, warnings: imported.warnings);
    }
    throw const NotAProgramFile();
  } on FormatException {
    throw const NotAProgramFile();
  } on TypeError {
    // A JSON file of another shape.
    throw const NotAProgramFile();
  }
}

/// Wraps a bare v2 program into an export with no history; an export
/// passes through as it is.
String asLegacyExport(String source) {
  final Object? json = jsonDecode(source);
  if (json is! Map<String, Object?> || json['program'] is Map) return source;
  return jsonEncode({
    'programId': json['program_id'],
    'cycleCount': 1,
    'program': json,
  });
}
