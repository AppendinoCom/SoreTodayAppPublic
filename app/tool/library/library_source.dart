// The source of the bundled exercise library: exercises.json next to this
// file, one exercise a line. The steps are our own words, written from how
// the lift works.
import 'dart:convert';
import 'dart:io';

import 'package:soretoday/domain/library/equipment.dart';
import 'package:soretoday/domain/library/exercise_library.dart';
import 'package:soretoday/domain/library/muscles.dart';

/// Where the source is, relative to app/.
const librarySourceFile = 'tool/library/exercises.json';

/// What the app bundles, relative to app/.
const libraryAssetFile = 'assets/library/exercises.json';

/// The most a step may say; a phone shows it in two or three lines.
const longestStep = 125;

/// The exercises as they are written down, in the order of the file.
List<LibraryEntry> readLibrarySource() => [
  for (final entry in jsonDecode(
    File(librarySourceFile).readAsStringSync(),
  ) as List<Object?>)
    LibraryEntry.fromJson(entry! as Map<String, Object?>),
];

/// The library of [entries]: sorted by id, its version made of its content.
ExerciseLibrary libraryOf(List<LibraryEntry> entries) {
  final sorted = [...entries]..sort((a, b) => a.id.compareTo(b.id));
  return ExerciseLibrary(
    version: libraryVersionOf(
      jsonEncode([for (final entry in sorted) entry.toJson()]),
    ),
    entries: sorted,
  );
}

/// The text of the asset.
String libraryAssetOf(ExerciseLibrary library) =>
    '${jsonEncode(library.toJson())}\n';

/// What is wrong with [entries], one line each; empty when nothing is.
List<String> libraryMistakes(List<LibraryEntry> entries) {
  final ids = <String>{};
  final names = <String>{};
  return [
    for (final entry in entries) ...[
      if (!ids.add(entry.id)) '${entry.id}: the id is there twice',
      if (!names.add(entry.name.toLowerCase()))
        '${entry.id}: the name ${entry.name} is there twice',
      for (final mistake in _mistakesOf(entry))
        '${entry.id} ${entry.name}: $mistake',
    ],
  ];
}

Iterable<String> _mistakesOf(LibraryEntry entry) sync* {
  final primary = entry.primaryMuscles;
  if (primary.isEmpty) yield 'no muscle';
  for (final muscle in [...primary, ...entry.secondaryMuscles]) {
    if (!muscleVocabulary.contains(muscle)) yield 'unknown muscle $muscle';
  }
  if (primary.any(entry.secondaryMuscles.contains)) {
    yield 'a muscle is primary and secondary';
  }
  if (entry.equipment.isEmpty) yield 'no equipment';
  for (final equipment in entry.equipment) {
    if (!Equipment.isKnown(equipment)) yield 'unknown equipment $equipment';
  }
  if (entry.steps.length < 3 || entry.steps.length > 6) {
    yield '${entry.steps.length} steps, not 3 to 6';
  }
  for (final step in entry.steps) {
    if (!_sentence.hasMatch(step)) yield 'not a sentence: $step';
    if (step.length > longestStep) yield 'too long: $step';
  }
}

final _sentence = RegExp(r'^[A-Z][^{}]*[A-Za-z0-9)]\.$');
