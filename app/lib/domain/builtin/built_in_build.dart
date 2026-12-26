import '../library/exercise_library.dart';
import '../library/exercise_matching.dart';
import '../library/exercise_names.dart';
import '../library/muscles.dart';
import '../model/exercise.dart';
import '../model/program.dart';
import 'built_in_program.dart';
import 'program_categories.dart';

/// A program to ship with the app, and where it goes.
class BuiltInSource {
  const BuiltInSource({
    required this.file,
    required this.collection,
    required this.categories,
    this.formerIds = const [],
    this.publicCopy,
  });

  /// The program file written for the app, and the folder it goes to.
  final String file;
  final String collection;

  /// Where it belongs in the catalogue; the equipment is read from the
  /// program.
  final ProgramCategories categories;

  /// Ids a lifter's copy may already carry, e.g. the one it had in the
  /// old app when the program's own replaces it.
  final List<String> formerIds;

  /// See [BuiltInProgram.publicCopy].
  final String? publicCopy;

  BuiltInSource withPublicCopy(String? id) => BuiltInSource(
    file: file,
    collection: collection,
    categories: categories,
    formerIds: formerIds,
    publicCopy: id,
  );
}

/// A built-in program as the app ships it.
class BuiltInBuild {
  const BuiltInBuild({
    required this.program,
    required this.entry,
    required this.unmatched,
  });

  final Program program;
  final BuiltInProgram entry;

  /// Names of the program's exercises the bundled library has no entry for.
  final List<String> unmatched;
}

/// Pairs every exercise of [program] with its entry of the bundled
/// library: the library id and, where the program names none the app knows,
/// the equipment and the muscles. Steps are not copied; the app takes them
/// from the library.
///
/// [links] pairs names the matcher cannot pair; a name linked to none
/// stays unpaired.
///
/// A public plan shows a video only where the library has no picture of
/// the exercise: the app has its own animation of the others.
BuiltInBuild buildBuiltInProgram(
  Program program,
  BuiltInSource source,
  LibraryMatcher matcher, {
  Map<String, ExerciseLink> links = const {},
}) {
  final keepsVideos = source.collection != builtInProgramsDir;
  final unmatched = <String>[];
  final paired = program.withExercises([
    for (final exercise in program.exercises)
      _paired(
        exercise,
        _entryFor(exercise.name, matcher, links),
        unmatched,
        keepsVideo: keepsVideos,
      ),
  ]);
  return BuiltInBuild(
    program: paired,
    entry: builtInEntryOf(
      paired,
      file: source.file,
      collection: source.collection,
      categories: source.categories,
      formerIds: source.formerIds,
      publicCopy: source.publicCopy,
    ),
    unmatched: unmatched,
  );
}

LibraryEntry? _entryFor(
  String name,
  LibraryMatcher matcher,
  Map<String, ExerciseLink> links,
) {
  final link = links[name];
  if (link == null) return matcher.match(name);
  final id = link.id;
  if (id == null) return null;
  final entry = matcher.library.byId[id];
  if (entry == null) throw ArgumentError('"$name" links to no entry: $id');
  return entry;
}

Exercise _paired(
  Exercise exercise,
  LibraryEntry? entry,
  List<String> unmatched, {
  required bool keepsVideo,
}) {
  final known = _knownMuscles(exercise.primaryMuscles);
  if (entry == null) {
    unmatched.add(exercise.name);
    return exercise.copyWith(primaryMuscles: known);
  }
  final primary = known.isEmpty ? entry.primaryMuscles : known;
  return exercise.copyWith(
    libraryId: () => entry.id,
    videoUrl: keepsVideo ? null : () => null,
    primaryMuscles: primary,
    secondaryMuscles: [
      for (final muscle in entry.secondaryMuscles)
        if (!primary.contains(muscle)) muscle,
    ],
    equipment: exercise.equipment.isEmpty ? entry.equipment : null,
  );
}

/// The muscles the app's vocabulary knows, in its spelling. Programs also
/// carry labels such as `Weak Point` that name no muscle.
List<String> _knownMuscles(List<String> muscles) {
  final vocabulary = muscleVocabulary.toSet();
  return [
    for (final muscle in muscles.map(canonicalMuscle))
      if (vocabulary.contains(muscle)) muscle,
  ];
}
