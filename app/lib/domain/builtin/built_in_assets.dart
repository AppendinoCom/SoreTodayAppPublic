import 'dart:convert';

import '../library/exercise_matching.dart';
import '../library/exercise_names.dart';
import '../model/program.dart';
import '../program_file.dart';
import 'built_in_build.dart';
import 'built_in_program.dart';
import 'former_exercises.dart';

/// Every built-in program file, as the build tool writes it.
class BuiltInAssets {
  const BuiltInAssets(this.builds, this.files, this.conflicts);

  final List<BuiltInBuild> builds;

  /// Path to its text: every program file, the index of every collection,
  /// one without programs included, and what its exercises said before.
  final Map<String, String> files;

  /// Exercise ids that two programs give to different exercises. The app
  /// keeps one exercise per id, so there must be none. Two spellings of
  /// one exercise (`EZ-Bar Curl`, `EZ Bar Curl`) are no conflict.
  final List<String> conflicts;
}

/// Writes every source, its program read with [read], into the files of
/// [builtInCollections]. [shipped] is everything the versions so far said
/// about their exercises, by collection: what they no longer say or have
/// goes along, too.
BuiltInAssets buildBuiltInAssets(
  List<BuiltInSource> sources,
  Program Function(BuiltInSource source) read,
  LibraryMatcher matcher, {
  Map<String, ExerciseLink> links = const {},
  Map<String, FormerExercises> shipped = const {},
}) {
  final builds = [
    for (final source in sources)
      buildBuiltInProgram(read(source), source, matcher, links: links),
  ];
  final former = _formerOf(builds, shipped);
  return BuiltInAssets(builds, {
    for (final collection in builtInCollections)
      ..._filesOf(
        collection,
        _buildsOf(collection, builds),
        former[collection]!,
      ),
  }, _conflicts(builds));
}

List<BuiltInBuild> _buildsOf(String collection, List<BuiltInBuild> builds) => [
  for (final build in builds)
    if (build.entry.collection == collection) build,
];

/// What the exercises of each collection said before. Each has only what
/// its own programs said, so an exercise the public one shares with the
/// owner's brings none of their texts along.
Map<String, FormerExercises> _formerOf(
  List<BuiltInBuild> builds,
  Map<String, FormerExercises> shipped,
) => {
  for (final collection in builtInCollections)
    collection: (shipped[collection] ?? const FormerExercises()).before(
      [
        for (final build in _buildsOf(collection, builds))
          ...build.program.exercises,
      ],
      programs: {
        for (final build in _buildsOf(collection, builds))
          build.program: build.entry.formerIds,
      },
    ),
};

Map<String, String> _filesOf(
  String collection,
  List<BuiltInBuild> builds,
  FormerExercises former,
) {
  final index = BuiltInIndex([for (final build in builds) build.entry]);
  return {
    for (final build in builds)
      build.entry.asset: encodeProgramFile(build.program),
    '$collection/$builtInIndexFile':
        '${const JsonEncoder.withIndent('  ').convert(index.toJson())}\n',
    if (!former.isEmpty) '$collection/$formerExercisesFile': former.encode(),
  };
}

List<String> _conflicts(List<BuiltInBuild> builds) {
  final names = <String, String>{};
  return [
    for (final build in builds)
      for (final exercise in build.program.exercises)
        if (matchKey(names[exercise.id] ??= exercise.name) !=
            matchKey(exercise.name))
          '${exercise.id}: "${names[exercise.id]}" and "${exercise.name}"',
  ];
}
