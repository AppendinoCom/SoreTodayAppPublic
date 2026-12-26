import 'package:collection/collection.dart';

import '../../domain/gym/gym.dart';
import '../../domain/gym/gym_fit.dart';
import '../../domain/library/exercise_matching.dart';
import '../../domain/library/library_link.dart';
import '../../domain/library/library_seed.dart';
import '../../domain/library/muscles.dart';
import '../../domain/model/exercise.dart';
import '../../domain/text/fold_text.dart';

export '../../domain/text/fold_text.dart' show foldText;

/// How the exercise list is cut into sections.
enum ExerciseGrouping { alphabet, muscle }

/// Which exercises the list shows, by where they come from.
enum ExerciseScope {
  all,

  /// Those the lifter has trained.
  used,

  /// Those the lifter made.
  mine,

  /// Those of the bundled library, also where a program brought them.
  library,
}

/// What the lifter narrowed the exercise list down to.
class ExerciseFilter {
  const ExerciseFilter({
    this.query = '',
    this.muscles = const {},
    this.equipment = const {},
    this.scope = ExerciseScope.all,
    this.gym,
  });

  final String query;

  /// Only exercises of any of these muscle groups; empty is all of them.
  /// A name of a whole region (`Back`) takes every muscle of it.
  final Set<String> muscles;

  /// Only exercises done with any of these; empty is all of them.
  final Set<String> equipment;

  final ExerciseScope scope;

  /// Only exercises this gym has the equipment for; `null` is all of
  /// them. An exercise that does not say what it needs always passes.
  final Gym? gym;

  bool get hasQuery => query.trim().isNotEmpty;

  /// Whether the lifter narrowed the list down. The gym does not count:
  /// it is where they train, not something they are looking for.
  bool get isActive =>
      hasQuery ||
      muscles.isNotEmpty ||
      equipment.isNotEmpty ||
      scope != ExerciseScope.all;

  ExerciseFilter copyWith({
    String? query,
    Set<String>? muscles,
    Set<String>? equipment,
    ExerciseScope? scope,
    Gym? Function()? gym,
  }) => ExerciseFilter(
    query: query ?? this.query,
    muscles: muscles ?? this.muscles,
    equipment: equipment ?? this.equipment,
    scope: scope ?? this.scope,
    gym: gym == null ? this.gym : gym(),
  );
}

/// A run of exercises under one heading: a letter or a muscle group. The
/// heading is empty for search results and for exercises without a
/// muscle group.
class ExerciseSection {
  const ExerciseSection(this.title, this.exercises);

  final String title;
  final List<Exercise> exercises;
}

/// The exercises a lifter can browse, made ready for searching once so
/// that a keystroke only compares strings: deleted ones are left out, an
/// exercise of the library that a program also brought shows once, and
/// all are sorted by name.
class ExerciseIndex {
  ExerciseIndex(Iterable<Exercise> exercises, {this.used = const {}})
    : _entries = [
        for (final exercise in browsableExercises(exercises, used: used))
          _Entry(exercise),
      ]..sort((a, b) => a.name.compareTo(b.name));

  /// The ids of the exercises the lifter has trained.
  final Set<String> used;
  final List<_Entry> _entries;

  int get length => _entries.length;
  bool get isEmpty => _entries.isEmpty;

  /// The exercises that pass [filter], by name. With a query, those whose
  /// name starts with it come first, then those with a word that does.
  List<Exercise> find(ExerciseFilter filter) {
    final query = _Query(filter.query);
    final found = [
      for (final entry in _entries)
        if (_passes(entry, filter) && query.matches(entry)) entry,
    ];
    if (!query.isEmpty) mergeSort(found, compare: query.byRank);
    return [for (final entry in found) entry.exercise];
  }

  /// How many exercises pass [filter].
  int count(ExerciseFilter filter) {
    final query = _Query(filter.query);
    return _entries
        .where((entry) => _passes(entry, filter) && query.matches(entry))
        .length;
  }

  /// [find] cut into sections by [grouping], search results in one.
  List<ExerciseSection> sections(
    ExerciseFilter filter, {
    ExerciseGrouping grouping = ExerciseGrouping.alphabet,
  }) {
    final found = find(filter);
    if (found.isEmpty) return const [];
    if (filter.hasQuery) return [ExerciseSection('', found)];
    final sections = groupBy(
      found,
      (Exercise exercise) => switch (grouping) {
        ExerciseGrouping.alphabet => _initial(exercise.name),
        // Filtered to muscles, everything sits under the one it was
        // found by.
        ExerciseGrouping.muscle => _muscleHeading(exercise, filter.muscles),
      },
    );
    final titles = sections.keys.sorted(
      grouping == ExerciseGrouping.muscle ? _byBody : _byLetter,
    );
    return [
      for (final title in titles) ExerciseSection(title, sections[title]!),
    ];
  }

  /// The muscle groups exercises are filed under, head to toe, those the
  /// vocabulary does not know last.
  List<String> get muscles => {
    for (final entry in _entries)
      for (final muscle in entry.exercise.primaryMuscles)
        canonicalMuscle(muscle),
  }.sorted(_byBody);

  /// The exercises trained most recently, the latest first. [lastTrained]
  /// says when each was; with a [gym], only those it has the equipment
  /// for.
  List<Exercise> recent(
    Map<String, DateTime> lastTrained, {
    int limit = 8,
    Gym? gym,
  }) {
    final trained = [
      for (final entry in _entries)
        if (lastTrained.containsKey(entry.exercise.id) &&
            canDoIn(entry.exercise, gym))
          entry.exercise,
    ];
    mergeSort(
      trained,
      compare: (Exercise a, Exercise b) =>
          lastTrained[b.id]!.compareTo(lastTrained[a.id]!),
    );
    return trained.take(limit).toList();
  }

  bool _passes(_Entry entry, ExerciseFilter filter) {
    final exercise = entry.exercise;
    if (!canDoIn(exercise, filter.gym)) return false;
    final inScope = switch (filter.scope) {
      ExerciseScope.all => true,
      ExerciseScope.used => used.contains(exercise.id),
      ExerciseScope.mine => exercise.isCustom,
      ExerciseScope.library =>
        exercise.source == ExerciseSource.library ||
            isLinkedToLibrary(exercise),
    };
    if (!inScope) return false;
    if (filter.muscles.isNotEmpty &&
        _muscleFound(exercise, filter.muscles) == null) {
      return false;
    }
    return filter.equipment.isEmpty ||
        exercise.equipment.any(filter.equipment.contains);
  }
}

/// The first of [wanted], head to toe, that [exercise] works as a primary
/// muscle; `null` when it works none of them.
String? _muscleFound(Exercise exercise, Set<String> wanted) {
  for (final muscle in wanted.sorted(_byBody)) {
    if (exercise.primaryMuscles.any((m) => muscleMatches(muscle, m))) {
      return muscle;
    }
  }
  return null;
}

/// The heading [exercise] is filed under by muscle: the muscle it was
/// found by, or its first muscle group when the list is not filtered.
String _muscleHeading(Exercise exercise, Set<String> wanted) =>
    _muscleFound(exercise, wanted) ??
    canonicalMuscle(exercise.primaryMuscles.firstOrNull ?? '');

/// The exercises that pass [filter], in sections by [grouping]; see
/// [ExerciseIndex], which a screen keeps instead of asking this each time.
List<ExerciseSection> exerciseSections(
  Iterable<Exercise> exercises, {
  ExerciseFilter filter = const ExerciseFilter(),
  ExerciseGrouping grouping = ExerciseGrouping.alphabet,
  Set<String> used = const {},
}) => ExerciseIndex(exercises, used: used).sections(filter, grouping: grouping);

/// An exercise with what a search compares.
class _Entry {
  _Entry(this.exercise) : name = foldText(exercise.name) {
    // The name and its words as they are matched: `DB Curls` is also
    // found as `dumbbell curl`. A translated one is found in English too.
    final stored = exercise.storedName;
    final english = exercise.englishName == null ? '' : foldText(stored);
    text = '$name $english ${nameWords(stored).join(' ')}';
    words = name.split(RegExp(r'[^\p{L}\p{N}]+', unicode: true));
  }

  final Exercise exercise;
  final String name;
  late final String text;
  late final List<String> words;
}

/// What the lifter typed, as it is compared with an [_Entry].
class _Query {
  _Query(String query) : text = foldText(query) {
    for (final word in text.split(' ')) {
      if (word.isEmpty) continue;
      // `db` also finds what says `dumbbell`, `rdl` what says both
      // `romanian` and `deadlift`.
      final other = nameWords(word)..remove(word);
      _words.add((word, other.toList()));
    }
  }

  final String text;
  final _words = <(String, List<String>)>[];

  bool get isEmpty => _words.isEmpty;

  bool matches(_Entry entry) => _words.every(
    (word) =>
        entry.text.contains(word.$1) ||
        (word.$2.isNotEmpty && word.$2.every(entry.text.contains)),
  );

  int _rank(_Entry entry) {
    if (entry.name.startsWith(text)) return 0;
    return entry.words.any((word) => word.startsWith(_words.first.$1)) ? 1 : 2;
  }

  int byRank(_Entry a, _Entry b) => _rank(a).compareTo(_rank(b));
}

/// The heading a name is filed under: its first letter, for Korean the
/// first consonant, and `#` for a digit or a Chinese character, of which
/// there are too many to be headings.
String _initial(String name) {
  final folded = foldText(name);
  if (folded.isEmpty) return '#';
  final first = String.fromCharCode(folded.runes.first).toUpperCase();
  final syllable = first.runes.first - 0xac00;
  if (syllable >= 0 && syllable < 11172) return _consonants[syllable ~/ 588];
  return _letter.hasMatch(first) ? first : '#';
}

const _consonants = 'ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ';
final _letter = RegExp(r'(?!\p{Script=Han})\p{L}', unicode: true);

/// Letters in order, exercises without one last.
int _byLetter(String a, String b) {
  if ((a == '#') != (b == '#')) return a == '#' ? 1 : -1;
  return a.compareTo(b);
}

final _bodyOrder = {
  for (final (index, muscle) in muscleVocabulary.indexed) muscle: index,
};

/// Muscles head to toe, then names the vocabulary does not know, then
/// exercises without a muscle group.
int _byBody(String a, String b) {
  if (a.isEmpty != b.isEmpty) return a.isEmpty ? 1 : -1;
  final aAt = _bodyOrder[a], bAt = _bodyOrder[b];
  if (aAt != null && bAt != null) return aAt.compareTo(bAt);
  if ((aAt == null) != (bAt == null)) return aAt == null ? 1 : -1;
  return a.compareTo(b);
}
