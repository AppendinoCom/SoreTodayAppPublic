import '../model/exercise.dart';
import 'tally.dart';

/// Name of a v2 alternative entry.
String legacyAlternativeName(Map<String, Object?> alternative) =>
    (alternative['name'] ?? alternative['exercise name'] ?? '') as String;

/// Alternatives of a v2 exercise entry.
List<Map<String, Object?>> legacyAlternatives(Map<String, Object?> exercise) =>
    ((exercise['alternatives'] as List<Object?>?) ?? const [])
        .cast<Map<String, Object?>>();

/// Exercises of a v2 program, deduplicated by name.
///
/// v2 repeats the note, video and alternatives in every week; the
/// catalogue keeps the most frequent value of each as the exercise default.
class LegacyCatalog {
  LegacyCatalog(Iterable<Map<String, Object?>> exerciseEntries) {
    for (final entry in exerciseEntries) {
      final stats = _statsOf(entry['exercise name']! as String);
      stats.notes.add((entry['notes'] as String?) ?? '');
      stats.addMuscle(entry['muscle_group']);
      stats.addVideo(stats.mainVideos, entry['youtube url']);
      final alternatives = legacyAlternatives(entry);
      stats.substitutions.add([
        for (final alternative in alternatives)
          legacyAlternativeName(alternative),
      ]);
      for (final alternative in alternatives) {
        final altStats = _statsOf(legacyAlternativeName(alternative));
        altStats.addMuscle(alternative['muscle_group']);
        altStats.addVideo(
          altStats.alternativeVideos,
          alternative['youtube url'] ?? alternative['youtube_url'],
        );
      }
    }
  }

  final _ids = SlugRegistry();
  final _stats = <String, _ExerciseStats>{};

  String idOf(String name) => _ids.idOf(name);

  /// Default note of the exercise; empty when it has none.
  String noteOf(String name) => _stats[name]?.notes.top ?? '';

  /// Names of the exercise's default substitutions.
  List<String> substitutionsOf(String name) =>
      _stats[name]?.substitutions.top ?? const [];

  List<Exercise> get exercises => [
    for (final entry in _stats.entries) _exercise(entry.key, entry.value),
  ];

  /// Exercises whose video link differs between weeks or days.
  List<String> get videoConflicts => [
    for (final entry in _stats.entries)
      if (entry.value.mainVideos.distinct > 1) entry.key,
  ];

  _ExerciseStats _statsOf(String name) {
    idOf(name);
    return _stats.putIfAbsent(name, _ExerciseStats.new);
  }

  Exercise _exercise(String name, _ExerciseStats stats) {
    final note = stats.notes.top ?? '';
    final muscles = stats.muscles.top ?? '';
    return Exercise(
      id: idOf(name),
      name: name,
      primaryMuscles: [
        for (final muscle in muscles.split('/'))
          if (muscle.trim().isNotEmpty) muscle.trim(),
      ],
      videoUrl: stats.mainVideos.top ?? stats.alternativeVideos.top,
      note: note.isEmpty ? null : note,
      substitutionIds: [
        for (final substitute in substitutionsOf(name)) idOf(substitute),
      ],
    );
  }
}

class _ExerciseStats {
  final notes = Tally<String>();
  final muscles = Tally<String>();
  final mainVideos = Tally<String>();
  final alternativeVideos = Tally<String>();
  final substitutions = Tally<List<String>>();

  void addMuscle(Object? value) {
    if (value is String && value.isNotEmpty) muscles.add(value);
  }

  void addVideo(Tally<String> videos, Object? value) {
    if (value is String && value.isNotEmpty) videos.add(value);
  }
}
