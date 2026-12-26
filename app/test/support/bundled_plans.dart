import 'dart:convert';
import 'dart:io';

import 'package:soretoday/domain/builtin/built_in_program.dart';
import 'package:soretoday/domain/library/exercise_library.dart';
import 'package:soretoday/domain/library/exercise_matching.dart';
import 'package:soretoday/domain/library/library_seed.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/program_file.dart';
import 'package:soretoday/domain/templates/plan_templates.dart';

/// The plans that come with the app, read from its assets, with the
/// exercises as the app has them once the library is seeded: library
/// exercises under `lib.<id>`, a program's own exercises enriched from the
/// library where they lack muscles.
class BundledPlans {
  BundledPlans._(this.exercises, this.programs, this.templates);

  factory BundledPlans.load() {
    final library = decodeExerciseLibrary(
      File('assets/library/exercises.json').readAsStringSync(),
    );
    final matcher = LibraryMatcher(library);
    final exercises = {
      for (final entry in library.entries) entry.exerciseId: entry.toExercise(),
    };
    final index = BuiltInIndex.merged([
      for (final collection in builtInCollections)
        if (File('$collection/$builtInIndexFile') case final file
            when file.existsSync())
          BuiltInIndex.fromJson(
            jsonDecode(file.readAsStringSync()) as Map<String, Object?>,
            collection: collection,
          ),
    ]);
    final programs = [
      for (final entry in index.programs)
        // Its public copy trains the same.
        if (entry.publicCopy == null)
          _enriched(
            decodeProgramFile(File(entry.asset).readAsStringSync()),
            matcher,
          ),
    ];
    final templates = PlanTemplates.fromJson(
      jsonDecode(File('assets/templates/plans.json').readAsStringSync())
          as Map<String, Object?>,
    );
    return BundledPlans._(exercises, programs, templates);
  }

  final Map<String, Exercise> exercises;

  /// The built-in programs, in the order of their index.
  final List<Program> programs;
  final PlanTemplates templates;

  /// The template programs as the lifter gets them.
  List<Program> get templatePrograms => [
    for (final template in templates.programs)
      templates.buildProgram(template, id: template.id, languageCode: 'en'),
  ];
}

Program _enriched(Program program, LibraryMatcher matcher) =>
    program.withExercises([
      for (final exercise in program.exercises)
        switch (matcher.library.byId[exercise.libraryId] ??
            matcher.match(exercise.name)) {
          final entry? => enrichFromLibrary(exercise, entry),
          null => exercise,
        },
    ]);
