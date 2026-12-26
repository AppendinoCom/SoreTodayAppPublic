/// The muscle vocabulary: the names exercises carry in `primaryMuscles`
/// and `secondaryMuscles`. Programs brought the first of them as English
/// words, so the names stay English words; the app translates them when
/// it shows them. A program may still name a muscle the vocabulary does
/// not know; such a name is kept as it is.
abstract final class Muscle {
  static const chest = 'Chest';
  static const back = 'Back';
  static const lats = 'Lats';
  static const midBack = 'Mid Back';
  static const lowerBack = 'Lower Back';
  static const traps = 'Traps';
  static const neck = 'Neck';
  static const shoulders = 'Shoulders';
  static const frontDelts = 'Front Delts';
  static const sideDelts = 'Side Delts';
  static const rearDelts = 'Rear Delts';
  static const biceps = 'Biceps';
  static const triceps = 'Triceps';
  static const forearms = 'Forearms';
  static const abs = 'Abs';
  static const obliques = 'Obliques';
  static const serratus = 'Serratus';
  static const glutes = 'Glutes';
  static const quads = 'Quads';
  static const hamstrings = 'Hamstrings';
  static const adductors = 'Adductors';
  static const abductors = 'Abductors';
  static const hipFlexors = 'Hip Flexors';
  static const calves = 'Calves';
  static const legs = 'Legs';
  static const fullBody = 'Full Body';
  static const cardio = 'Cardio';
}

/// The part of the body a muscle belongs to; the app colours and files
/// exercises by it.
enum MuscleRegion { chest, back, shoulders, arms, core, legs, cardio, other }

/// Every muscle of the vocabulary under its region, in the order a form
/// or a filter offers them: head to toe, the general name first.
const musclesByRegion = <MuscleRegion, List<String>>{
  MuscleRegion.chest: [Muscle.chest],
  MuscleRegion.back: [
    Muscle.back,
    Muscle.lats,
    Muscle.midBack,
    Muscle.lowerBack,
    Muscle.traps,
    Muscle.neck,
  ],
  MuscleRegion.shoulders: [
    Muscle.shoulders,
    Muscle.frontDelts,
    Muscle.sideDelts,
    Muscle.rearDelts,
  ],
  MuscleRegion.arms: [Muscle.biceps, Muscle.triceps, Muscle.forearms],
  MuscleRegion.core: [Muscle.abs, Muscle.obliques, Muscle.serratus],
  MuscleRegion.legs: [
    Muscle.legs,
    Muscle.quads,
    Muscle.hamstrings,
    Muscle.glutes,
    Muscle.adductors,
    Muscle.abductors,
    Muscle.hipFlexors,
    Muscle.calves,
  ],
  MuscleRegion.cardio: [Muscle.cardio],
  MuscleRegion.other: [Muscle.fullBody],
};

/// Every muscle of the vocabulary, head to toe.
final muscleVocabulary = [
  for (final muscles in musclesByRegion.values) ...muscles,
];

/// Names that stand for their whole region: an exercise for the lats is
/// also one for the back.
const _wholeRegion = {Muscle.back, Muscle.shoulders, Muscle.legs};

final _regionByKey = {
  for (final MapEntry(key: region, value: muscles) in musclesByRegion.entries)
    for (final muscle in muscles) muscleKey(muscle): region,
};

final _nameByKey = {
  for (final muscle in muscleVocabulary) muscleKey(muscle): muscle,
};

/// A muscle name as it is compared: `side-delts`, `Side Delts` and
/// ` side delts` are one muscle.
String muscleKey(String muscle) =>
    muscle.trim().toLowerCase().replaceAll(RegExp(r'[-_\s]+'), ' ');

/// The vocabulary's spelling of [muscle], or [muscle] itself, trimmed,
/// when the vocabulary does not know it.
String canonicalMuscle(String muscle) =>
    _nameByKey[muscleKey(muscle)] ?? muscle.trim();

/// The region of [muscle]; [MuscleRegion.other] for an unknown name.
MuscleRegion muscleRegionOf(String muscle) =>
    _regionByKey[muscleKey(muscle)] ?? MuscleRegion.other;

/// Whether an exercise for [muscle] answers a search for [wanted]: the
/// same muscle, or any muscle of the region when [wanted] names a whole
/// region (`Back` finds lats and traps, `Lats` finds only lats).
bool muscleMatches(String wanted, String muscle) {
  final wantedKey = muscleKey(wanted);
  if (wantedKey == muscleKey(muscle)) return true;
  final name = _nameByKey[wantedKey];
  return name != null &&
      _wholeRegion.contains(name) &&
      muscleRegionOf(muscle) == _regionByKey[wantedKey];
}
