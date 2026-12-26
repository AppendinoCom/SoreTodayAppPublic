import 'dart:convert';

import '../model/exercise.dart';
import '../model/slot.dart';

/// Prefix of the row id of a library exercise: library entry `0025` is
/// the exercise `lib.0025`.
const libraryIdPrefix = 'lib.';

/// One exercise of the bundled library.
class LibraryEntry {
  const LibraryEntry({
    required this.id,
    required this.name,
    this.primaryMuscles = const [],
    this.secondaryMuscles = const [],
    this.equipment = const [],
    this.steps = const [],
    this.inputMode,
  });

  factory LibraryEntry.fromJson(Map<String, Object?> json) => LibraryEntry(
    id: json['id']! as String,
    name: json['name']! as String,
    primaryMuscles: _strings(json['muscles']),
    secondaryMuscles: _strings(json['secondary']),
    equipment: _strings(json['equipment']),
    steps: _strings(json['steps']),
    inputMode: json['input'] == null
        ? null
        : SetInputMode.fromJson(json['input'] as String?),
  );

  /// The number of the exercise in the library; never changes.
  final String id;
  final String name;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;
  final List<String> equipment;
  final List<String> steps;

  /// `null` is weight and repetitions.
  final SetInputMode? inputMode;

  /// The id of this entry's row among the app's exercises.
  String get exerciseId => '$libraryIdPrefix$id';

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    if (primaryMuscles.isNotEmpty) 'muscles': primaryMuscles,
    if (secondaryMuscles.isNotEmpty) 'secondary': secondaryMuscles,
    if (equipment.isNotEmpty) 'equipment': equipment,
    if (steps.isNotEmpty) 'steps': steps,
    'input': ?inputMode?.name,
  };

  /// This entry as an exercise of the app.
  Exercise toExercise() => Exercise(
    id: exerciseId,
    name: name,
    primaryMuscles: primaryMuscles,
    secondaryMuscles: secondaryMuscles,
    equipment: equipment,
    inputMode: inputMode,
    source: ExerciseSource.library,
    libraryId: id,
    instructions: steps,
  );
}

/// The exercise library bundled with the app.
class ExerciseLibrary {
  ExerciseLibrary({required this.version, required this.entries});

  /// Changes whenever the content does; the app brings the library into
  /// its database again when it sees another version than last time.
  final String version;
  final List<LibraryEntry> entries;

  late final Map<String, LibraryEntry> byId = {
    for (final entry in entries) entry.id: entry,
  };

  Map<String, Object?> toJson() => {
    'version': version,
    'exercises': [for (final entry in entries) entry.toJson()],
  };
}

/// A version that changes whenever the library's content does: the
/// format number and a hash of [content].
String libraryVersionOf(String content, {int format = 1}) {
  // FNV-1a, 32 bit.
  var hash = 0x811c9dc5;
  for (final unit in content.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return '$format-${hash.toRadixString(16).padLeft(8, '0')}';
}

/// Reads the library asset.
ExerciseLibrary decodeExerciseLibrary(String text) {
  final json = jsonDecode(text) as Map<String, Object?>;
  return ExerciseLibrary(
    version: json['version']! as String,
    entries: [
      for (final entry in json['exercises']! as List<Object?>)
        LibraryEntry.fromJson(entry! as Map<String, Object?>),
    ],
  );
}

List<String> _strings(Object? value) =>
    value == null ? const [] : (value as List<Object?>).cast<String>();
