import '../library/equipment.dart';
import 'coarse_equipment.dart';
import 'equipment_items.dart';
import 'equipment_needs.dart';

/// A word pattern of an exercise name and the items it is done on.
typedef _Rule = (RegExp pattern, Set<String> items);

_Rule _r(String pattern, Set<String> items) => (RegExp(pattern), items);

/// The need of an exercise that lists the coarse value [id], placed on
/// specific items by its [name] (lower case, see `normalizedName`);
/// `null` when no rule knows the exercise.
EquipmentNeed? coarseRule(String id, String name) {
  final rules = _rules[id];
  if (rules == null) return null;
  for (final (pattern, items) in rules) {
    if (pattern.hasMatch(name)) {
      return EquipmentNeed(items, label: items.first);
    }
  }
  return null;
}

final Map<String, List<_Rule>> _rules = {
  Equipment.machine: _machine,
  Equipment.sledMachine: [
    _r(r'hack|lying squat', {GymItem.hackSquat, GymItem.pendulumSquat}),
    _r(r'press|calf|45', {GymItem.legPress}),
  ],
  Equipment.cardioMachine: _cardio,
  Equipment.cable: _cable,
  Equipment.band: [
    _r(r'assisted', {GymItem.pullUpBands}),
    _r(r'abduction|monster|lateral walk|hip lift|glute|clam', {
      GymItem.loopBands,
      GymItem.resistanceBands,
    }),
    _r(r'.', {GymItem.resistanceBands, GymItem.pullUpBands}),
  ],
  Equipment.rope: [
    _r(r'battl', {GymItem.battleRopes}),
    _r(r'climb|london bridge', {GymItem.climbingRope}),
    _r(r'jump|skip', {GymItem.jumpRope}),
    _r(r'stretch|pose|peroneal|tibialis', {
      GymItem.stretchingStrap,
      GymItem.resistanceBands,
    }),
  ],
  Equipment.addedWeight: [
    _r(r'pull up|chin|dip|muscle up', {
      GymItem.dipBelt,
      GymItem.weightVest,
      GymItem.dumbbell,
      GymItem.kettlebell,
    }),
    _r(r'.', {
      ...coarseNeedItems[Equipment.addedWeight]!,
      GymItem.medicineBall,
    }),
  ],
};

final List<_Rule> _machine = [
  _r(r'assisted', {GymItem.assistedPullUp}),
  _r(r'lying.*leg curl', {GymItem.lyingLegCurl}),
  _r(r'seated.*leg curl', {GymItem.seatedLegCurl}),
  _r(r'(kneeling|standing).*leg curl', {GymItem.standingLegCurl}),
  _r(r'leg curl', {
    GymItem.lyingLegCurl,
    GymItem.seatedLegCurl,
    GymItem.standingLegCurl,
  }),
  _r(r'leg extension', {GymItem.legExtension}),
  _r(r'seated .*calf|calf .*seated|seated calf', {GymItem.seatedCalfRaise}),
  _r(r'calf', {GymItem.standingCalfRaise, GymItem.legPress}),
  _r(r'leg press', {GymItem.legPress}),
  _r(r'hip abduction', {GymItem.hipAbductor}),
  _r(r'hip adduction', {GymItem.hipAdductor}),
  _r(r'hip extension|kickback', {GymItem.gluteKickback}),
  _r(r'hip thrust|glute bridge', {GymItem.hipThrustMachine}),
  _r(r'reverse hyper', {GymItem.reverseHyper}),
  _r(r'back extension|good morning', {GymItem.backExtension}),
  _r(r'crunch|leg raise', {GymItem.abCrunchMachine}),
  _r(r'twist', {GymItem.rotaryTorso}),
  _r(r'pullover', {GymItem.pulloverMachine}),
  _r(r'incline .*press', {GymItem.inclineChestPress}),
  _r(r'chest press|inner chest|decline .*press', {GymItem.chestPress}),
  _r(r'fly|pec deck', {GymItem.pecDeck}),
  _r(r'shoulder press|military press', {GymItem.shoulderPress}),
  _r(r'lateral raise', {GymItem.lateralRaiseMachine}),
  _r(r't bar', {GymItem.tBarRow}),
  _r(r'pulldown|vertical row', {GymItem.latPulldown, GymItem.pulldownMachine}),
  _r(r'row', {GymItem.rowMachine}),
  _r(r'curl', {GymItem.bicepCurlMachine}),
  _r(r'tricep|dip', {GymItem.tricepsMachine}),
  _r(r'squat', {GymItem.hackSquat, GymItem.pendulumSquat, GymItem.beltSquat}),
  _r(r'gripper', {GymItem.handGripper}),
];

final List<_Rule> _cardio = [
  _r(r'cross trainer|elliptical', {GymItem.elliptical}),
  _r(r'hands? bike|arm (bike|ergometer)', {GymItem.armErgometer}),
  _r(r'bike|cycl', {
    GymItem.stationaryBike,
    GymItem.spinBike,
    GymItem.recumbentBike,
    GymItem.airBike,
  }),
  _r(r'ski', {GymItem.skiErg}),
  _r(r'step ?mill|stair', {GymItem.stairClimber}),
  _r(r'treadmill', {GymItem.treadmill}),
  _r(r'row', {GymItem.rowingMachine}),
];

final List<_Rule> _cable = [
  _r(r'straight arm|one arm .*pulldown|kneeling .*pulldown', cableColumns),
  _r(r'pulldown', {GymItem.latPulldown}),
  _r(r'one arm|single arm', cableColumns),
  _r(r'fly|cross ?over|crossovers', {
    GymItem.cableCrossover,
    GymItem.dualCable,
  }),
  _r(r'seated .*row|row .*seated', {...cableColumns, GymItem.seatedCableRow}),
  _r(r'.', cableColumns),
];
