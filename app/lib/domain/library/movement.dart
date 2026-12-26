import '../model/exercise.dart';
import '../model/slot.dart';
import 'equipment.dart';
import 'muscles.dart';

/// The kind of movement an exercise is. Two exercises of one family
/// train the same thing the same way, so one can stand in for the other.
enum MovementFamily {
  squat(isCompound: true),
  lunge(isCompound: true),

  /// Deadlifts, good mornings, back extensions.
  hinge(isCompound: true),

  /// Hip thrusts, glute bridges, frog pumps.
  bridge(isCompound: true),

  /// Cleans, snatches, swings, thrusters.
  power(isCompound: true),

  /// Bench, chest and floor presses, push-ups.
  horizontalPress(isCompound: true),
  overheadPress(isCompound: true),
  dip(isCompound: true),
  pullUp(isCompound: true),
  pulldown(isCompound: true),
  row(isCompound: true),
  uprightRow(isCompound: true),
  legExtension,
  legCurl,
  calfRaise,

  /// Hip adduction and abduction, glute kickbacks.
  hipIsolation,
  fly,
  pullover,
  lateralRaise,
  frontRaise,

  /// Reverse flies, face pulls, rear delt raises, band pull-aparts.
  rearFly,
  shrug,
  curl,
  tricepsExtension,
  forearm,
  core,
  other;

  const MovementFamily({this.isCompound = false});

  /// Moves several joints and so carries a workout; done first.
  final bool isCompound;
}

/// Name patterns of the families, tried in order: the first that is found
/// in an exercise's name decides, so the narrower one stands first
/// (`leg curl` before `curl`, `split squat` before `squat`). Each stands
/// for its plural too. The API reads names by the same table
/// (`api/src/engine/library/movement.ts`); `fixtures/movement-families.json`
/// holds the two together.
final _byName = <(RegExp, MovementFamily)>[
  // A raise that is swung up is still that raise.
  (_names(r'lateral raise swing'), MovementFamily.lateralRaise),
  (_names(r'rear delt swing'), MovementFamily.rearFly),
  // A clean or snatch grip is a way to hold the bar, not the lift.
  (
    _names(r'(clean|snatch)(?![- ]grip)|jerk|thruster|swing'),
    MovementFamily.power,
  ),
  (
    _names(
      r'(leg|ham|hamstring) curl|(?<!reverse[- ])nordic|femoral|glute[- ]ham|'
      r'inverse leg',
    ),
    MovementFamily.legCurl,
  ),
  // Also done on the leg extension machine.
  (_names(r'hip thrust'), MovementFamily.bridge),
  (_names(r'leg extension|reverse[- ]nordic'), MovementFamily.legExtension),
  (_names(r'calf|calves|toe (raise|press)'), MovementFamily.calfRaise),
  (
    _names(r'(ad|ab)duct(ion|or)|glute kick(back|down)|donkey kick(back)?'),
    MovementFamily.hipIsolation,
  ),
  (_names(r'wrist|finger|gripper|hand squeeze'), MovementFamily.forearm),
  (_names(r'lunge|split squat|step[- ]up'), MovementFamily.lunge),
  (_names(r'squat|leg press'), MovementFamily.squat),
  (
    _names(r'(?<!(neck|london|side) )bridge|hip lift|frog pump'),
    MovementFamily.bridge,
  ),
  (
    _names(
      r'deadlift|rdl|(rack|block) pull|good morning|pull[- ]through|'
      r'hyperextension|reverse hyper|back extension',
    ),
    MovementFamily.hinge,
  ),
  (_names(r'upright row'), MovementFamily.uprightRow),
  (
    _names(
      r'revers(e)?[- ](?!grip)([^ ]+ ){0,2}(fl(ye?|ies)|cross-?over)|'
      r'rear fl(ye?|ies)|rear delt(oid)?|deltoid rear|rear lateral|face pull|'
      r'pull[- ]apart|reverse pec deck',
    ),
    MovementFamily.rearFly,
  ),
  // The cage of a dip station is no pull-up.
  (_names(r'(pull|chin)[- ]?up(?! cage)|chin'), MovementFamily.pullUp),
  (_names(r'pull[- ]?down'), MovementFamily.pulldown),
  (
    _names(r'pull-?over|lat pull-in|lat pull-around|lat prayer'),
    MovementFamily.pullover,
  ),
  (_names(r'row'), MovementFamily.row),
  (_names(r'shrug'), MovementFamily.shrug),
  (_names(r'lateral raise'), MovementFamily.lateralRaise),
  (_names(r'front (shoulder )?raise|forward raise'), MovementFamily.frontRaise),
  (_names(r'fl(ye?|ies)|cross-?over|pec deck'), MovementFamily.fly),
  (_names(r'dip'), MovementFamily.dip),
  (
    _names(
      r'(push|press)[- ]?down|triceps? extension|french press|kickback|'
      r'skull ?crusher|lying extension|overhead extension',
    ),
    MovementFamily.tricepsExtension,
  ),
  // Not every curl bends the elbow: a neck curl, a curl-up.
  (_names(r'(?<!(neck|lower back) )curl(?![- ]up)'), MovementFamily.curl),
  (
    _names(
      r'shoulder press|overhead press|military press|arnold press|'
      r'push press|seated press|(handstand|pike) push[- ]?up',
    ),
    MovementFamily.overheadPress,
  ),
  (
    _names(r'bench press|chest press|floor press|push[- ]?up'),
    MovementFamily.horizontalPress,
  ),
  (
    _names(
      r'crunch|sit[- ]?up|curl[- ]up|v-up|leg raise|leg[- ]hip raise|'
      r"knee raise|captain'?s chair|roll-?out|rollerout|twist|side bend|"
      r'side bridge|plank|dead bug|dragon flag|hollow (body|hold)|l-sit|'
      r'pallof press|wood ?chop(per)?',
    ),
    MovementFamily.core,
  ),
];

/// Any of [alternatives] as whole words, one or many of it.
RegExp _names(String alternatives) => _words('(?:$alternatives)(?:es|s)?');

RegExp _words(String alternatives) => RegExp('\\b($alternatives)\\b');

/// The movement family of [exercise], read from its name; where the name
/// only says `press`, `raise` or `extension`, the muscle it trains tells
/// which one is meant.
MovementFamily movementOf(Exercise exercise) {
  final name = exercise.storedName.toLowerCase();
  for (final (pattern, family) in _byName) {
    if (pattern.hasMatch(name)) return family;
  }
  final region = exercise.primaryMuscles.isEmpty
      ? MuscleRegion.other
      : muscleRegionOf(exercise.primaryMuscles.first);
  final isTriceps = exercise.primaryMuscles.any(
    (muscle) => muscleKey(muscle) == muscleKey(Muscle.triceps),
  );
  if (_press.hasMatch(name)) {
    if (isTriceps) return MovementFamily.horizontalPress;
    return switch (region) {
      MuscleRegion.shoulders => MovementFamily.overheadPress,
      MuscleRegion.chest => MovementFamily.horizontalPress,
      MuscleRegion.legs => MovementFamily.squat,
      _ => MovementFamily.other,
    };
  }
  if (_extension.hasMatch(name) && isTriceps) {
    return MovementFamily.tricepsExtension;
  }
  if (_raise.hasMatch(name) && region == MuscleRegion.shoulders) {
    return MovementFamily.lateralRaise;
  }
  return MovementFamily.other;
}

final _press = _words('press(es)?');
final _extension = _words('extensions?');
final _raise = _words('raises?');

final _notTraining = _words(
  r'stretch|pose|yoga|circles|foam|walk|run|jump rope|burpee|boxing',
);

/// Whether [exercise] is strength work a plan can prescribe sets and
/// repetitions for: not a stretch, not cardio, not something held or done
/// for time.
bool isStrengthExercise(Exercise exercise) {
  if (exercise.inputMode == SetInputMode.time ||
      exercise.inputMode == SetInputMode.distance) {
    return false;
  }
  if (exercise.equipment.contains(Equipment.cardioMachine) ||
      exercise.equipment.contains(Equipment.foamRoller)) {
    return false;
  }
  if (exercise.primaryMuscles.any(
    (muscle) => muscleRegionOf(muscle) == MuscleRegion.cardio,
  )) {
    return false;
  }
  return !_notTraining.hasMatch(exercise.storedName.toLowerCase());
}

/// How an exercise is loaded; exercises of one class feel alike.
enum EquipmentClass { freeWeight, machine, bodyweight, other }

/// Whether [exercise] is done with the body's own weight (a pull-up, a
/// crunch, a dip, a weighted pull-up): what the lifter enters as weight
/// is added weight, and an empty weight is bodyweight only. The lifter's
/// own exercises count when they name such equipment.
bool isBodyweightExercise(Exercise? exercise) =>
    exercise != null && equipmentClassOf(exercise) == EquipmentClass.bodyweight;

/// The class of the equipment [exercise] is known by; `null` when it does
/// not say what it needs.
EquipmentClass? equipmentClassOf(Exercise exercise) =>
    switch (exercise.equipment.firstOrNull) {
      null => null,
      Equipment.barbell ||
      Equipment.dumbbell ||
      Equipment.kettlebell ||
      Equipment.ezBar ||
      Equipment.trapBar => EquipmentClass.freeWeight,
      Equipment.cable ||
      Equipment.machine ||
      Equipment.smithMachine ||
      Equipment.sledMachine => EquipmentClass.machine,
      Equipment.bodyweight ||
      Equipment.pullUpBar ||
      Equipment.dipStation ||
      Equipment.addedWeight => EquipmentClass.bodyweight,
      _ => EquipmentClass.other,
    };
