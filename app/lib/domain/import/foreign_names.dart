import '../library/equipment.dart';
import '../library/exercise_library.dart';
import '../library/exercise_matching.dart';
import '../library/muscles.dart';
import 'fitbod_names.dart';
import 'foreign_history.dart';

/// Names other apps give common lifts, with the library entry each one
/// means. The library writes `Barbell Full Squat` where Hevy and Strong
/// write `Squat (Barbell)`; matching by words alone cannot tell which of
/// thirty squats that is. A name without equipment means the barbell
/// version, as those apps assume. Extend this table to match more.
const _aliases = <String, String>{
  'Squat': 'Barbell Full Squat',
  'Back Squat': 'Barbell Full Squat',
  'Squat (Barbell)': 'Barbell Full Squat',
  'Barbell Squat': 'Barbell Full Squat',
  'Flat Barbell Bench Press': 'Barbell Bench Press',
  'Flat Bench Press': 'Barbell Bench Press',
  'Incline Barbell Bench Press': 'Barbell Incline Bench Press',
  'Lat Pulldown': 'Cable Pulldown',
  'Lat Pulldown (Cable)': 'Cable Pulldown',
  'Lat Pulldown (Machine)': 'Cable Pulldown',
  'Leg Press': 'Sled 45° Leg Press',
  'Leg Press (Machine)': 'Sled 45° Leg Press',
  'Seated Cable Row': 'Cable Seated Row',
  'Seated Row (Cable)': 'Cable Seated Row',
  'Seated Cable Row - V Grip (Cable)': 'Cable Seated Row',
  'Seated Cable Row - Bar Grip': 'Cable Seated Row',
  'Shoulder Press (Dumbbell)': 'Dumbbell Seated Shoulder Press',
  'Seated Shoulder Press (Dumbbell)': 'Dumbbell Seated Shoulder Press',
  'Seated Dumbbell Press': 'Dumbbell Seated Shoulder Press',
  'Dumbbell Curl': 'Dumbbell Biceps Curl',
  'Triceps Pushdown': 'Cable Pushdown',
  'Tricep Pushdown': 'Cable Pushdown',
  'Triceps Pushdown (Cable - Straight Bar)': 'Cable Pushdown',
  'Triceps Rope Pushdown': 'Cable Pushdown (With Rope Attachment)',
  'Rope Pushdown': 'Cable Pushdown (With Rope Attachment)',
  'Skullcrusher (Barbell)': 'Barbell Lying Triceps Extension Skull Crusher',
  'Skull Crusher': 'Barbell Lying Triceps Extension Skull Crusher',
  'Standing Calf Raise': 'Machine Standing Calf Raise',
  'Standing Calf Raise (Machine)': 'Machine Standing Calf Raise',
  'Calf Raise (Machine)': 'Machine Standing Calf Raise',
  'Cable Crossover': 'Cable Standing Fly',
  'Cable Fly': 'Cable Standing Fly',
  'Cable Fly Crossovers': 'Cable Standing Fly',
  'Chest Dip': 'Chest Dip',
  'Dips': 'Chest Dip',
  'Dip': 'Chest Dip',
  'Triceps Dip': 'Triceps Dip',
  'Crunch': 'Crunch Floor',
  'Crunches': 'Crunch Floor',
  'Running': 'Run',
  'Run': 'Run',
  'Treadmill': 'Run (Equipment)',
  'Running (Treadmill)': 'Run (Equipment)',
};

/// Remarks in parentheses that do not say which exercise it is.
final _bodyweightRemark = RegExp(
  r'\s*\((body ?weight)\)',
  caseSensitive: false,
);

/// Finds library entries for the names other apps write.
class ForeignNameMatcher {
  factory ForeignNameMatcher(LibraryMatcher matcher) {
    final byName = <String, LibraryEntry>{};
    for (final entry in matcher.library.entries) {
      // Of two entries with one name the library's comes before the app's
      // own cardio.
      byName.putIfAbsent(entry.name, () => entry);
    }
    return ForeignNameMatcher._(
      matcher,
      {
        for (final MapEntry(key: foreign, value: name) in _aliases.entries)
          matchKey(foreign): ?byName[name],
      },
      {
        for (final MapEntry(key: foreign, value: name) in fitbodNames.entries)
          matchKey(foreign): byName[name],
      },
    );
  }

  ForeignNameMatcher._(this._library, this._aliased, this._fitbod);

  final LibraryMatcher _library;
  final Map<String, LibraryEntry> _aliased;

  /// What Fitbod's names mean, `null` for one the library does not have.
  final Map<String, LibraryEntry?> _fitbod;

  /// The library entry [name] means in a file of [format], or `null` when
  /// there is none or the name could mean several.
  LibraryEntry? match(String name, [ForeignFormat? format]) {
    final key = matchKey(name);
    if (format == ForeignFormat.fitbod && _fitbod.containsKey(key)) {
      return _fitbod[key];
    }
    final aliased = _aliased[key];
    if (aliased != null) return aliased;
    final direct = _library.match(name);
    if (direct != null) return direct;
    final plain = name.replaceAll(_bodyweightRemark, '');
    return plain == name ? null : _library.match(plain);
  }
}

/// Muscles that the categories of FitNotes and similar apps stand for.
const _categoryMuscles = <String, String>{
  'chest': Muscle.chest,
  'back': Muscle.back,
  'lats': Muscle.lats,
  'traps': Muscle.traps,
  'shoulders': Muscle.shoulders,
  'delts': Muscle.shoulders,
  'biceps': Muscle.biceps,
  'triceps': Muscle.triceps,
  'arms': Muscle.biceps,
  'forearms': Muscle.forearms,
  'abs': Muscle.abs,
  'core': Muscle.abs,
  'obliques': Muscle.obliques,
  'legs': Muscle.legs,
  'quads': Muscle.quads,
  'quadriceps': Muscle.quads,
  'hamstrings': Muscle.hamstrings,
  'glutes': Muscle.glutes,
  'calves': Muscle.calves,
  'neck': Muscle.neck,
  'cardio': Muscle.cardio,
  'full body': Muscle.fullBody,
};

/// The muscle a category like `Chest` names, if this app knows it.
String? muscleOfCategory(String? category) =>
    category == null ? null : _categoryMuscles[category.trim().toLowerCase()];

/// Equipment that Hevy and Strong put in parentheses after a name.
const _equipmentWords = <String, String>{
  'barbell': Equipment.barbell,
  'dumbbell': Equipment.dumbbell,
  'kettlebell': Equipment.kettlebell,
  'cable': Equipment.cable,
  'machine': Equipment.machine,
  'smith machine': Equipment.smithMachine,
  'band': Equipment.band,
  'resistance band': Equipment.band,
  'bodyweight': Equipment.bodyweight,
  'ez bar': Equipment.ezBar,
  'trap bar': Equipment.trapBar,
  'weighted': Equipment.addedWeight,
};

/// The equipment the parentheses of a name like `Curl (Dumbbell)` give.
List<String> equipmentOfName(String name) {
  final remark = RegExp(r'\(([^)]*)\)\s*$').firstMatch(name)?.group(1);
  if (remark == null) return const [];
  final equipment = _equipmentWords[remark.trim().toLowerCase()];
  return equipment == null ? const [] : [equipment];
}
