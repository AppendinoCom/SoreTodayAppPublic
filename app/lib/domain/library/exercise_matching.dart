import '../text/fold_text.dart';
import 'exercise_library.dart';

/// Remarks in a name that say how to train the exercise that day, not
/// which exercise it is.
final _remark = RegExp(r'\((heavy|back[- ]?off|optional|light weight|v\d+)\)');

/// A superset label in front of a name: `A1: Machine Hip Adduction`.
final _supersetLabel = RegExp(r'^[a-z]\d\s*:\s*');

/// Two words that are written as one, apart or with a hyphen.
const _joined = {
  ('pull', 'up'): 'pullup',
  ('push', 'up'): 'pushup',
  ('chin', 'up'): 'chinup',
  ('sit', 'up'): 'situp',
  ('step', 'up'): 'stepup',
  ('muscle', 'up'): 'muscleup',
  ('pull', 'down'): 'pulldown',
  ('push', 'down'): 'pushdown',
  ('press', 'down'): 'pushdown',
  ('pull', 'over'): 'pullover',
  ('cross', 'over'): 'crossover',
  ('kick', 'back'): 'kickback',
  ('skull', 'crusher'): 'skullcrusher',
  ('ez', 'bar'): 'ezbar',
  ('ez', 'barbell'): 'ezbar',
  ('smith', 'machine'): 'smith',
  ('pec', 'deck'): 'pecdeck',
  ('t', 'bar'): 'tbar',
};

/// Other spellings of a word; one word may stand for several.
const _aliases = <String, List<String>>{
  'db': ['dumbbell'],
  'bb': ['barbell'],
  'kb': ['kettlebell'],
  'ez': ['ezbar'],
  'rdl': ['romanian', 'deadlift'],
  'ohp': ['overhead', 'press'],
  'flye': ['fly'],
  'bicep': ['biceps'],
  'tricep': ['triceps'],
  'pressdown': ['pushdown'],
  'calve': ['calf'],
  // Another word for a machine with a fixed path.
  'lever': ['machine'],
  '1': ['one'],
  'single': ['one'],
  '2': ['two'],
};

const _fillers = {'the', 'a', 'an', 'with', 'w', 'and', 'of'};
const _notPlural = {'biceps', 'triceps', 'abs', 'press', 'cross', 'swiss'};

/// The words that tell an exercise apart, in no order: `Incline DB Curl`
/// and `dumbbell incline curls` give the same words.
Set<String> nameWords(String name) {
  final text = foldText(name)
      .replaceAll(_remark, ' ')
      .replaceFirst(_supersetLabel, '')
      .replaceAll('w/', 'with ');
  final words = [
    for (final word in text.split(RegExp('[^a-z0-9]+')))
      if (word.isNotEmpty) _singular(word),
  ];
  final joined = <String>[];
  for (var i = 0; i < words.length; i++) {
    final pair = i + 1 < words.length
        ? _joined[(words[i], words[i + 1])]
        : null;
    joined.add(pair ?? words[i]);
    if (pair != null) i++;
  }
  return {
    for (final word in joined)
      if (!_fillers.contains(word)) ...(_aliases[word] ?? [word]),
  };
}

String _singular(String word) {
  if (word.length < 3 || !word.endsWith('s') || _notPlural.contains(word)) {
    return word;
  }
  if (word.endsWith('ss')) return word;
  for (final ending in const ['ches', 'shes', 'sses', 'xes']) {
    if (word.endsWith(ending)) return word.substring(0, word.length - 2);
  }
  return word.substring(0, word.length - 1);
}

/// What two names of the same exercise have in common.
String matchKey(String name) => _keyOf(nameWords(name));

String _keyOf(Iterable<String> words) => (words.toList()..sort()).join(' ');

/// Equipment a name may leave unsaid: `Leg Extension` is the machine,
/// `Hammer Curl` the dumbbell one. Nobody leaves a Smith machine or a
/// band unsaid.
const _unsaidEquipment = ['machine', 'sled', 'barbell', 'dumbbell'];

/// Lifts that mean the barbell when a name gives no equipment.
final _barbellByDefault = {
  for (final name in const [
    'bench press',
    'incline bench press',
    'decline bench press',
    'close grip bench press',
    'deadlift',
    'romanian deadlift',
    'front squat',
    'bent over row',
    'hip thrust',
    'good morning',
  ])
    matchKey(name),
};

/// Finds the library's entry for an exercise known by another name.
class LibraryMatcher {
  LibraryMatcher(this.library) {
    for (final entry in library.entries) {
      final key = matchKey(entry.name);
      final known = _byKey[key];
      // Of entries that differ only in a remark, the plainest name wins.
      if (known == null || entry.name.length < known.name.length) {
        _byKey[key] = entry;
      }
    }
  }

  final ExerciseLibrary library;
  final _byKey = <String, LibraryEntry>{};

  /// The entry that [name] names: the same words in any order and
  /// spelling, or the same words and one piece of equipment the name
  /// leaves unsaid, if only one entry fits. `null` when none or several
  /// do; a wrong match would give an exercise the wrong equipment.
  LibraryEntry? match(String name) {
    final words = nameWords(name);
    if (words.isEmpty) return null;
    final key = _keyOf(words);
    final exact = _byKey[key];
    if (exact != null) return exact;
    final withEquipment = {
      for (final equipment in _unsaidEquipment)
        if (!words.contains(equipment))
          equipment: ?_byKey[_keyOf({...words, equipment})],
    };
    if (withEquipment.length == 1) return withEquipment.values.single;
    return _barbellByDefault.contains(key) ? withEquipment['barbell'] : null;
  }
}
