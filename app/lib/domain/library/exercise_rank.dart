import '../model/exercise.dart';
import 'equipment.dart';
import 'movement.dart';

/// How much of a staple [exercise] is: the lifts every gym-goer knows
/// score 1.6, plain barbell, dumbbell, cable and machine exercises close
/// to 1, the fourth variant of a one-arm lift on a ball close to 0. Read
/// from the name and the equipment; a guide for choosing among exercises
/// that train the same thing, nothing more.
double stapleScore(Exercise exercise) {
  final name = exercise.storedName.toLowerCase();
  if (_staples.contains(name)) return 1.6;
  final plain = name.replaceAll(_brackets, ' ');
  final words = plain.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
  var score = switch (words) {
    <= 2 => 1.0,
    3 => 0.9,
    4 => 0.65,
    5 => 0.45,
    _ => 0.25,
  };
  if (plain.length != name.length) score *= 0.6;
  score *= _equipmentWeight[exercise.equipment.firstOrNull] ?? 0.6;
  if (exercise.equipment.contains(Equipment.pullUpBar) ||
      exercise.equipment.contains(Equipment.dipStation)) {
    score *= 1.2;
  }
  if (_feat.hasMatch(name)) {
    score *= 0.25;
  } else if (_variant.hasMatch(name)) {
    score *= 0.6;
  }
  if (movementOf(exercise) == MovementFamily.other) score *= 0.4;
  // What a program or the lifter chose is worth more than a guess.
  if (exercise.source != ExerciseSource.library) score *= 1.15;
  return score;
}

final _brackets = RegExp(r'\([^)]*\)');

const _equipmentWeight = {
  Equipment.barbell: 1.0,
  Equipment.dumbbell: 1.0,
  Equipment.cable: 0.95,
  Equipment.machine: 0.95,
  Equipment.sledMachine: 1.0,
  Equipment.ezBar: 0.9,
  Equipment.trapBar: 0.9,
  Equipment.bodyweight: 0.8,
  Equipment.smithMachine: 0.75,
  Equipment.kettlebell: 0.7,
  Equipment.addedWeight: 0.6,
  Equipment.band: 0.55,
  Equipment.abWheel: 0.6,
  Equipment.stabilityBall: 0.35,
  Equipment.medicineBall: 0.35,
  Equipment.bosu: 0.3,
  Equipment.rope: 0.3,
  Equipment.other: 0.2,
};

/// Gymnastic feats and stunts: nothing to hand a lifter unasked.
final _feat = RegExp(
  r'\b(planche|maltese|lever|muscle[- ]up|handstand|flag|impossible|'
  r'korean|skin the cat|one arm chin|archer|clap|plyo|superman|kipping|'
  r'stalder|pistol|jefferson|zercher|frankenstein|guillotine|bradford)\b',
);

/// Marks of a variant of a plainer exercise.
final _variant = RegExp(
  r'\b(one arm|one leg|single|alternate|alternating|assisted|kneeling|'
  r'jump|isometric|wall|towel|suspended|ring|weighted|twisting|speed|'
  r'reverse[- ]grip|wide[- ]grip|close[- ]grip|narrow|floor|ball|bosu|'
  r'squatting|lying|prone|supine|decline|rear|behind|side)\b',
);

/// The lifts every gym-goer knows, as the bundled library names them.
const _staples = {
  // Chest
  'barbell bench press', 'dumbbell bench press', 'barbell incline bench press',
  'dumbbell incline bench press', 'machine chest press', 'push-up',
  'chest dip', 'dumbbell fly', 'cable middle fly', 'machine seated fly',
  'dumbbell incline fly',
  // Legs
  'barbell full squat', 'barbell front squat', 'dumbbell goblet squat',
  'sled 45° leg press', 'sled hack squat', 'dumbbell lunge', 'barbell lunge',
  'walking lunge', 'split squats', 'dumbbell single leg split squat',
  'barbell deadlift', 'barbell romanian deadlift',
  'dumbbell romanian deadlift', 'trap bar deadlift', 'hyperextension',
  'barbell glute bridge', 'machine leg extension', 'machine lying leg curl',
  'machine seated leg curl', 'machine standing calf raise',
  'machine seated calf raise', 'dumbbell standing calf raise',
  'bodyweight standing calf raise', 'machine seated hip adduction',
  'machine seated hip abduction',
  // Back
  'pull-up', 'chin-up', 'cable pulldown', 'cable bar lateral pulldown',
  'machine front pulldown', 'barbell bent over row', 'dumbbell bent over row',
  'dumbbell one arm bent-over row', 'cable seated row', 'machine seated row',
  'machine t bar row', 'inverted row', 'barbell shrug', 'dumbbell shrug',
  // Shoulders
  'barbell seated overhead press', 'dumbbell seated shoulder press',
  'dumbbell standing overhead press', 'machine shoulder press',
  'dumbbell arnold press', 'dumbbell lateral raise', 'cable lateral raise',
  'machine lateral raise', 'dumbbell front raise', 'dumbbell reverse fly',
  'machine seated reverse fly', 'dumbbell rear lateral raise',
  // Arms
  'barbell curl', 'dumbbell biceps curl', 'dumbbell hammer curl',
  'ez barbell curl', 'cable curl', 'dumbbell incline curl',
  'barbell preacher curl', 'machine preacher curl', 'cable pushdown',
  'triceps dip', 'barbell lying triceps extension',
  'dumbbell lying triceps extension', 'barbell close-grip bench press',
  'diamond push-up', 'machine triceps extension', 'barbell wrist curl',
  // Core
  'crunch floor', 'hanging leg raise', 'cable kneeling crunch',
  'reverse crunch', 'air bike', 'russian twist', 'decline crunch',
  'dead bug',
};
