import 'dart:convert';

import '../model/exercise.dart';
import 'exercise_library.dart';
import 'exercise_matching.dart';

/// What was decided by hand about the library exercise of a name.
class ExerciseLink {
  const ExerciseLink(this.id, {this.was});

  /// No library exercise is it.
  const ExerciseLink.none({this.was}) : id = null;

  factory ExerciseLink.fromJson(Object? json) => switch (json) {
    null => const ExerciseLink.none(),
    final String id => ExerciseLink(id),
    {'is': final String? id} => ExerciseLink(id, was: json['was'] as String?),
    _ => throw FormatException('No link', json),
  };

  /// The library exercise it is; `null` when none is.
  final String? id;

  /// The library exercise an earlier version took it for. An exercise
  /// still paired with that one is paired anew.
  final String? was;
}

/// The names decided by hand (`assets/library/exercise_links.json`): the
/// library id it is or `null` where none fits; `{"is": …, "was": id}` when
/// it was decided otherwise before. The
/// built-in programs are paired through it, and an imported copy of such a
/// program carries the same names.
Map<String, ExerciseLink> decodeExerciseLinks(String text) => {
  for (final MapEntry(:key, :value)
      in (jsonDecode(text) as Map<String, Object?>).entries)
    key: ExerciseLink.fromJson(value),
};

/// Finds the library exercise an exercise is by its name, sure or not at
/// all: a wrong match would give it the wrong steps and the wrong
/// picture, which is worse than none.
///
/// First the names decided by hand ([links], in any spelling that
/// [matchKey] holds equal), where "none fits" ends the search; then
/// [fallback], by default [LibraryMatcher.match]: the same words in any
/// order, or one piece of equipment the name leaves unsaid.
class ExerciseNameMatcher {
  ExerciseNameMatcher(
    this.matcher, {
    Map<String, ExerciseLink> links = const {},
    LibraryEntry? Function(String name)? fallback,
  }) : _links = {
         for (final MapEntry(:key, :value) in links.entries)
           matchKey(key): value,
       },
       _fallback = fallback ?? matcher.match;

  final LibraryMatcher matcher;
  final Map<String, ExerciseLink> _links;
  final LibraryEntry? Function(String name) _fallback;
  final _seen = <String, LibraryEntry?>{};

  ExerciseLibrary get library => matcher.library;

  /// The library entry [name] means; `null` when none or several could.
  LibraryEntry? match(String name) {
    if (_seen.containsKey(name)) return _seen[name];
    return _seen[name] = _match(name);
  }

  LibraryEntry? _match(String name) {
    final key = matchKey(name);
    if (key.isEmpty) return null;
    if (_links[key] case final link?) return library.byId[link.id];
    return _fallback(name);
  }

  /// Whether [exercise] is still paired with the library exercise an
  /// earlier version wrongly took its name for.
  bool isMispaired(Exercise exercise) {
    final was = _links[matchKey(exercise.storedName)]?.was;
    return was != null && exercise.libraryId == was;
  }
}
