import '../library/equipment.dart';
import 'equipment_items.dart';
import 'equipment_needs.dart';

/// An exercise name as the rules read it: lower case, hyphens and other
/// punctuation as spaces, single spaces.
String normalizedName(String name) => name
    .toLowerCase()
    .replaceAll(RegExp(r"[^a-z0-9°']+"), ' ')
    .replaceAll("'", '')
    .trim();

/// Equipment lifted on or from a bench when the name says so.
const _loaded = {
  Equipment.barbell,
  Equipment.dumbbell,
  Equipment.kettlebell,
  Equipment.ezBar,
  Equipment.smithMachine,
  Equipment.cable,
  Equipment.addedWeight,
  Equipment.band,
  Equipment.medicineBall,
};

/// Free weights a lifter sits on a bench for.
const _seatedWith = {
  Equipment.barbell,
  Equipment.dumbbell,
  Equipment.kettlebell,
  Equipment.ezBar,
};

const _flatBench = {
  GymItem.flatBench,
  GymItem.adjustableBench,
  GymItem.benchPressStation,
};

const _box = {
  GymItem.plyoBox,
  GymItem.stepPlatform,
  GymItem.flatBench,
  GymItem.adjustableBench,
};

bool _has(String name, String pattern) => RegExp(pattern).hasMatch(name);

/// What the [name] of an exercise says it is done on, beyond what it
/// lists in [listed]: a bench, a rack, a bar to hang from, a box.
List<EquipmentNeed> nameNeeds(String name, Set<String> listed) => [
  ?_benchNeed(name, listed),
  ?_rackNeed(name, listed),
  ?_hangNeed(name, listed),
  ..._bodyweightNeeds(name, listed),
];

EquipmentNeed? _benchNeed(String name, Set<String> listed) {
  if (_has(name, r'ball|bosu|machine|on box|floor|kneeling')) return null;
  if (listed.contains(Equipment.machine)) return null;
  final loaded = listed.any(_loaded.contains);
  if (loaded || listed.contains(Equipment.bench)) {
    if (_has(name, r'preacher')) {
      return EquipmentNeed({GymItem.preacherBench}, label: Equipment.bench);
    }
    if (_has(name, r'incline')) {
      return EquipmentNeed({
        GymItem.inclineBench,
        GymItem.adjustableBench,
      }, label: Equipment.bench);
    }
    if (_has(name, r'decline')) {
      return EquipmentNeed({
        GymItem.declineBench,
        GymItem.adjustableBench,
      }, label: Equipment.bench);
    }
  }
  final onBench =
      _has(name, r'\bbench\b|hip thrust') ||
      (listed.any(_seatedWith.contains) &&
          _has(name, r'\bseated\b') &&
          !_has(name, r'calf'));
  if (!onBench) return null;
  // A bench press needs a bench; "bench" in a name like "bench dip" also
  // means one, flat or adjustable.
  return EquipmentNeed(_flatBench, label: Equipment.bench);
}

EquipmentNeed? _rackNeed(String name, Set<String> listed) {
  if (!listed.contains(Equipment.barbell)) return null;
  if (_has(name, r'landmine')) {
    return EquipmentNeed({GymItem.landmine}, label: GymItem.landmine);
  }
  if (_has(name, r't bar')) {
    return EquipmentNeed({
      GymItem.landmine,
      GymItem.tBarRow,
    }, label: GymItem.landmine);
  }
  if (_has(name, r'bench press') && !_has(name, r'floor')) {
    return EquipmentNeed({
      GymItem.squatRack,
      GymItem.powerRack,
      GymItem.benchPressStation,
    }, label: GymItem.benchPressStation);
  }
  if (_has(name, r'squat') && !_has(name, r'jump|hack|zercher|split')) {
    return EquipmentNeed({
      GymItem.squatRack,
      GymItem.powerRack,
    }, label: GymItem.squatRack);
  }
  return null;
}

/// A bar to hang from, for pull-ups and chin-ups that list no bar.
EquipmentNeed? _hangNeed(String name, Set<String> listed) {
  if (listed.contains(Equipment.pullUpBar) ||
      listed.contains(Equipment.machine) ||
      listed.contains(Equipment.dipStation)) {
    return null;
  }
  final bodyLoaded =
      listed.contains(Equipment.bodyweight) ||
      listed.contains(Equipment.band) ||
      listed.contains(Equipment.addedWeight);
  if (!bodyLoaded) return null;
  if (_has(name, r'ring|bench|inverted|towel|suspend|row')) return null;
  if (!_has(name, r'pull ?ups?\b|chin ?ups?\b|\bchin\b|muscle ?up|dead hang')) {
    return null;
  }
  return EquipmentNeed({GymItem.pullUpBar}, label: Equipment.pullUpBar);
}

/// What bodyweight exercises are done on: parallel bars, rings, straps, a
/// box, a ball, a treadmill.
List<EquipmentNeed> _bodyweightNeeds(String name, Set<String> listed) => [
  if (_has(name, r'parallel bars|captains chair') &&
      !listed.contains(Equipment.dipStation))
    EquipmentNeed({
      GymItem.dipStation,
      GymItem.captainsChair,
    }, label: Equipment.dipStation),
  if (_has(name, r'\brings?\b'))
    EquipmentNeed({GymItem.rings}, label: GymItem.rings),
  if (_has(name, r'suspen|straps|\btrx\b') && !_has(name, r'strap\b'))
    EquipmentNeed({
      GymItem.suspensionTrainer,
      GymItem.rings,
    }, label: GymItem.suspensionTrainer),
  if (_has(name, r'box jump'))
    EquipmentNeed({GymItem.plyoBox}, label: GymItem.plyoBox)
  else if (_has(name, r'\bbox\b|step ?ups?\b'))
    EquipmentNeed(_box, label: GymItem.plyoBox),
  if (_has(name, r'exercise ball|stability ball|swiss ball') &&
      !listed.contains(Equipment.stabilityBall))
    EquipmentNeed({GymItem.stabilityBall}, label: Equipment.stabilityBall),
  if (_has(name, r'treadmill|run equipment') &&
      !listed.contains(Equipment.cardioMachine))
    EquipmentNeed({GymItem.treadmill}, label: GymItem.treadmill),
  if (_has(name, r'tire')) EquipmentNeed({GymItem.tire}, label: GymItem.tire),
  if (_has(name, r'sledge'))
    EquipmentNeed({GymItem.sledgehammer}, label: GymItem.sledgehammer),
];
