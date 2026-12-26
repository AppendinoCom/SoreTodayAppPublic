import 'catalogue_item.dart';

/// The ids of the gym equipment catalogue. Where an item is the same thing
/// as a value of the coarse vocabulary (`domain/library/equipment.dart`)
/// it keeps that id, so gyms and exercises that list it go on resolving.
abstract final class GymItem {
  // Free weights.
  static const dumbbell = 'dumbbell';
  static const adjustableDumbbells = 'adjustable-dumbbells';
  static const dumbbellHandles = 'dumbbell-handles';
  static const barbell = 'barbell';
  static const ezBar = 'ez-bar';
  static const trapBar = 'trap-bar';
  static const safetySquatBar = 'safety-squat-bar';
  static const fixedBarbells = 'fixed-barbells';
  static const weightPlates = 'weight-plates';
  static const kettlebell = 'kettlebell';
  static const medicineBall = 'medicine-ball';
  static const slamBall = 'slam-ball';
  static const sandbag = 'sandbag';
  static const weightVest = 'weight-vest';
  static const dipBelt = 'dip-belt';
  static const ankleWeights = 'ankle-weights';

  // Benches and racks.
  static const flatBench = 'flat-bench';
  static const adjustableBench = 'adjustable-bench';
  static const inclineBench = 'incline-bench';
  static const declineBench = 'decline-bench';
  static const benchPressStation = 'bench-press-station';
  static const preacherBench = 'preacher-bench';
  static const squatRack = 'squat-rack';
  static const powerRack = 'power-rack';
  static const smithMachine = 'smith-machine';
  static const pullUpBar = 'pull-up-bar';
  static const dipStation = 'dip-station';
  static const captainsChair = 'captains-chair';
  static const romanChair = 'roman-chair';
  static const gluteHamDeveloper = 'glute-ham-developer';
  static const landmine = 'landmine';
  static const plyoBox = 'plyo-box';
  static const stepPlatform = 'step-platform';

  // Cable.
  static const dualCable = 'dual-cable';
  static const cableCrossover = 'cable-crossover';
  static const singleCable = 'single-cable';
  static const latPulldown = 'lat-pulldown';
  static const seatedCableRow = 'seated-cable-row';
  static const ropeAttachment = 'rope-attachment';
  static const straightBarAttachment = 'straight-bar-attachment';
  static const vBarAttachment = 'v-bar-attachment';
  static const latBarAttachment = 'lat-bar-attachment';
  static const dHandles = 'd-handles';
  static const ankleStrap = 'ankle-strap';

  // Machines.
  static const legPress = 'leg-press';
  static const hackSquat = 'hack-squat';
  static const pendulumSquat = 'pendulum-squat';
  static const beltSquat = 'belt-squat';
  static const legExtension = 'leg-extension';
  static const seatedLegCurl = 'seated-leg-curl';
  static const lyingLegCurl = 'lying-leg-curl';
  static const standingLegCurl = 'standing-leg-curl';
  static const hipAbductor = 'hip-abductor';
  static const hipAdductor = 'hip-adductor';
  static const hipThrustMachine = 'hip-thrust-machine';
  static const gluteKickback = 'glute-kickback-machine';
  static const standingCalfRaise = 'standing-calf-raise';
  static const seatedCalfRaise = 'seated-calf-raise';
  static const chestPress = 'chest-press';
  static const inclineChestPress = 'incline-chest-press';
  static const pecDeck = 'pec-deck';
  static const shoulderPress = 'shoulder-press';
  static const lateralRaiseMachine = 'lateral-raise-machine';
  static const rowMachine = 'row-machine';
  static const tBarRow = 't-bar-row';
  static const pulldownMachine = 'pulldown-machine';
  static const pulloverMachine = 'pullover-machine';
  static const assistedPullUp = 'assisted-pull-up';
  static const bicepCurlMachine = 'bicep-curl-machine';
  static const tricepsMachine = 'triceps-machine';
  static const backExtension = 'back-extension-machine';
  static const reverseHyper = 'reverse-hyper';
  static const abCrunchMachine = 'ab-crunch-machine';
  static const rotaryTorso = 'rotary-torso';

  // Bands and suspension.
  static const resistanceBands = 'resistance-bands';
  static const loopBands = 'loop-bands';
  static const pullUpBands = 'pull-up-bands';
  static const suspensionTrainer = 'suspension-trainer';
  static const rings = 'gymnastic-rings';

  // Cardio.
  static const treadmill = 'treadmill';
  static const rowingMachine = 'rowing-machine';
  static const stationaryBike = 'stationary-bike';
  static const recumbentBike = 'recumbent-bike';
  static const spinBike = 'spin-bike';
  static const airBike = 'air-bike';
  static const elliptical = 'elliptical';
  static const stairClimber = 'stair-climber';
  static const skiErg = 'ski-erg';
  static const armErgometer = 'arm-ergometer';
  static const jumpRope = 'jump-rope';
  static const pool = 'pool';

  // Accessories.
  static const abWheel = 'ab-wheel';
  static const stabilityBall = 'stability-ball';
  static const bosu = 'bosu';
  static const foamRoller = 'foam-roller';
  static const exerciseMat = 'exercise-mat';
  static const sled = 'sled';
  static const battleRopes = 'battle-ropes';
  static const climbingRope = 'climbing-rope';
  static const stretchingStrap = 'stretching-strap';
  static const parallettes = 'parallettes';
  static const handGripper = 'hand-gripper';
  static const wristRoller = 'wrist-roller';
  static const tire = 'tire';
  static const sledgehammer = 'sledgehammer';
}

const _free = EquipmentCategory.freeWeights;
const _rack = EquipmentCategory.benchesRacks;
const _cable = EquipmentCategory.cable;
const _machine = EquipmentCategory.machines;
const _band = EquipmentCategory.bandsSuspension;
const _cardio = EquipmentCategory.cardio;
const _more = EquipmentCategory.accessories;

const _plates = WeightKind.plates;
const _stack = WeightKind.stack;

/// Every item, by category, in the order a form shows them.
const catalogueItems = <CatalogueItem>[
  CatalogueItem(
    GymItem.dumbbell,
    'Dumbbells',
    _free,
    icon: 'dumbbell',
    weights: WeightKind.dumbbells,
  ),
  CatalogueItem(
    GymItem.adjustableDumbbells,
    'Adjustable dumbbells',
    _free,
    icon: 'adjustable-dumbbell',
    weights: WeightKind.dumbbells,
  ),
  CatalogueItem(
    GymItem.dumbbellHandles,
    'Loadable dumbbell handles',
    _free,
    icon: 'dumbbell-handle',
    weights: _plates,
  ),
  CatalogueItem(
    GymItem.barbell,
    'Barbell',
    _free,
    icon: 'barbell',
    weights: _plates,
  ),
  CatalogueItem(
    GymItem.ezBar,
    'EZ curl bar',
    _free,
    icon: 'ez-bar',
    weights: _plates,
  ),
  CatalogueItem(
    GymItem.trapBar,
    'Trap bar',
    _free,
    icon: 'trap-bar',
    weights: _plates,
  ),
  CatalogueItem(
    GymItem.safetySquatBar,
    'Safety squat bar',
    _free,
    icon: 'safety-squat-bar',
    weights: _plates,
  ),
  CatalogueItem(
    GymItem.fixedBarbells,
    'Fixed-weight barbells',
    _free,
    icon: 'fixed-barbell',
  ),
  CatalogueItem(
    GymItem.weightPlates,
    'Weight plates',
    _free,
    icon: 'plate',
    weights: _plates,
  ),
  CatalogueItem(
    GymItem.kettlebell,
    'Kettlebells',
    _free,
    icon: 'kettlebell',
    weights: WeightKind.kettlebells,
  ),
  CatalogueItem(
    GymItem.medicineBall,
    'Medicine ball',
    _free,
    icon: 'medicine-ball',
  ),
  CatalogueItem(GymItem.slamBall, 'Slam ball', _free, icon: 'slam-ball'),
  CatalogueItem(GymItem.sandbag, 'Sandbag', _free, icon: 'sandbag'),
  CatalogueItem(GymItem.weightVest, 'Weight vest', _free, icon: 'vest'),
  CatalogueItem(GymItem.dipBelt, 'Dip belt', _free, icon: 'dip-belt'),
  CatalogueItem(
    GymItem.ankleWeights,
    'Ankle weights',
    _free,
    icon: 'ankle-weight',
  ),
  // Benches and racks.
  CatalogueItem(GymItem.flatBench, 'Flat bench', _rack, icon: 'flat-bench'),
  CatalogueItem(
    GymItem.adjustableBench,
    'Adjustable bench',
    _rack,
    icon: 'adjustable-bench',
  ),
  CatalogueItem(
    GymItem.inclineBench,
    'Incline bench',
    _rack,
    icon: 'incline-bench',
  ),
  CatalogueItem(
    GymItem.declineBench,
    'Decline bench',
    _rack,
    icon: 'decline-bench',
  ),
  CatalogueItem(
    GymItem.benchPressStation,
    'Bench press station',
    _rack,
    icon: 'bench-press-station',
  ),
  CatalogueItem(
    GymItem.preacherBench,
    'Preacher bench',
    _rack,
    icon: 'preacher-bench',
  ),
  CatalogueItem(GymItem.squatRack, 'Squat rack', _rack, icon: 'squat-rack'),
  CatalogueItem(GymItem.powerRack, 'Power rack', _rack, icon: 'power-rack'),
  CatalogueItem(
    GymItem.smithMachine,
    'Smith machine',
    _rack,
    icon: 'smith-machine',
    weights: _plates,
  ),
  CatalogueItem(GymItem.pullUpBar, 'Pull-up bar', _rack, icon: 'pull-up-bar'),
  CatalogueItem(GymItem.dipStation, 'Dip station', _rack, icon: 'dip-station'),
  CatalogueItem(
    GymItem.captainsChair,
    "Captain's chair",
    _rack,
    icon: 'captains-chair',
  ),
  CatalogueItem(
    GymItem.romanChair,
    'Hyperextension bench',
    _rack,
    icon: 'roman-chair',
  ),
  CatalogueItem(
    GymItem.gluteHamDeveloper,
    'Glute-ham developer',
    _rack,
    icon: 'ghd',
  ),
  CatalogueItem(GymItem.landmine, 'Landmine', _rack, icon: 'landmine'),
  CatalogueItem(GymItem.plyoBox, 'Plyo box', _rack, icon: 'plyo-box'),
  CatalogueItem(
    GymItem.stepPlatform,
    'Step platform',
    _rack,
    icon: 'step-platform',
  ),
  // Cable.
  CatalogueItem(
    GymItem.dualCable,
    'Dual adjustable pulley',
    _cable,
    icon: 'dual-cable',
    weights: _stack,
  ),
  CatalogueItem(
    GymItem.cableCrossover,
    'Cable crossover',
    _cable,
    icon: 'cable-crossover',
    weights: _stack,
  ),
  CatalogueItem(
    GymItem.singleCable,
    'Single cable column',
    _cable,
    icon: 'single-cable',
    weights: _stack,
  ),
  CatalogueItem(
    GymItem.latPulldown,
    'Lat pulldown',
    _cable,
    icon: 'lat-pulldown',
    weights: _stack,
  ),
  CatalogueItem(
    GymItem.seatedCableRow,
    'Seated cable row',
    _cable,
    icon: 'seated-row',
    weights: _stack,
  ),
  CatalogueItem(
    GymItem.ropeAttachment,
    'Rope attachment',
    _cable,
    icon: 'rope-attachment',
  ),
  CatalogueItem(
    GymItem.straightBarAttachment,
    'Straight bar attachment',
    _cable,
    icon: 'straight-bar-attachment',
  ),
  CatalogueItem(
    GymItem.vBarAttachment,
    'V-bar attachment',
    _cable,
    icon: 'v-bar',
  ),
  CatalogueItem(
    GymItem.latBarAttachment,
    'Lat bar attachment',
    _cable,
    icon: 'lat-bar',
  ),
  CatalogueItem(GymItem.dHandles, 'D-handles', _cable, icon: 'd-handle'),
  CatalogueItem(GymItem.ankleStrap, 'Ankle strap', _cable, icon: 'ankle-strap'),
  // Machines.
  CatalogueItem(
    GymItem.legPress,
    'Leg press',
    _machine,
    icon: 'leg-press',
    weights: _plates,
  ),
  CatalogueItem(
    GymItem.hackSquat,
    'Hack squat',
    _machine,
    icon: 'hack-squat',
    weights: _plates,
  ),
  CatalogueItem(
    GymItem.pendulumSquat,
    'Pendulum squat',
    _machine,
    icon: 'hack-squat',
    weights: _plates,
  ),
  CatalogueItem(
    GymItem.beltSquat,
    'Belt squat',
    _machine,
    icon: 'belt-squat',
    weights: _plates,
  ),
  CatalogueItem(
    GymItem.legExtension,
    'Leg extension',
    _machine,
    icon: 'leg-extension',
    weights: _stack,
  ),
  CatalogueItem(
    GymItem.seatedLegCurl,
    'Seated leg curl',
    _machine,
    icon: 'seated-leg-curl',
    weights: _stack,
  ),
  CatalogueItem(
    GymItem.lyingLegCurl,
    'Lying leg curl',
    _machine,
    icon: 'lying-leg-curl',
    weights: _stack,
  ),
  CatalogueItem(
    GymItem.standingLegCurl,
    'Standing leg curl',
    _machine,
    icon: 'standing-leg-curl',
    weights: _stack,
  ),
  CatalogueItem(
    GymItem.hipAbductor,
    'Hip abductor',
    _machine,
    icon: 'hip-abductor',
    weights: _stack,
  ),
  CatalogueItem(
    GymItem.hipAdductor,
    'Hip adductor',
    _machine,
    icon: 'hip-adductor',
    weights: _stack,
  ),
  CatalogueItem(
    GymItem.hipThrustMachine,
    'Hip thrust machine',
    _machine,
    icon: 'hip-thrust',
    weights: _plates,
  ),
  CatalogueItem(
    GymItem.gluteKickback,
    'Glute kickback machine',
    _machine,
    icon: 'glute-kickback',
    weights: _stack,
  ),
  CatalogueItem(
    GymItem.standingCalfRaise,
    'Standing calf raise',
    _machine,
    icon: 'standing-calf',
    weights: _stack,
  ),
  CatalogueItem(
    GymItem.seatedCalfRaise,
    'Seated calf raise',
    _machine,
    icon: 'seated-calf',
    weights: _plates,
  ),
  CatalogueItem(
    GymItem.chestPress,
    'Chest press',
    _machine,
    icon: 'chest-press',
    weights: _stack,
  ),
  CatalogueItem(
    GymItem.inclineChestPress,
    'Incline chest press',
    _machine,
    icon: 'incline-chest-press',
    weights: _plates,
  ),
  CatalogueItem(
    GymItem.pecDeck,
    'Pec deck / rear delt fly',
    _machine,
    icon: 'pec-deck',
    weights: _stack,
  ),
  CatalogueItem(
    GymItem.shoulderPress,
    'Shoulder press',
    _machine,
    icon: 'shoulder-press',
    weights: _stack,
  ),
  CatalogueItem(
    GymItem.lateralRaiseMachine,
    'Lateral raise machine',
    _machine,
    icon: 'lateral-raise',
    weights: _stack,
  ),
  CatalogueItem(
    GymItem.rowMachine,
    'Chest-supported row machine',
    _machine,
    icon: 'row-machine',
    weights: _stack,
  ),
  CatalogueItem(
    GymItem.tBarRow,
    'T-bar row',
    _machine,
    icon: 't-bar-row',
    weights: _plates,
  ),
  CatalogueItem(
    GymItem.pulldownMachine,
    'Plate-loaded pulldown',
    _machine,
    icon: 'lat-pulldown',
    weights: _plates,
  ),
  CatalogueItem(
    GymItem.pulloverMachine,
    'Pullover machine',
    _machine,
    icon: 'pullover',
    weights: _stack,
  ),
  CatalogueItem(
    GymItem.assistedPullUp,
    'Assisted pull-up / dip',
    _machine,
    icon: 'assisted-pull-up',
    weights: _stack,
  ),
  CatalogueItem(
    GymItem.bicepCurlMachine,
    'Bicep curl machine',
    _machine,
    icon: 'bicep-curl',
    weights: _stack,
  ),
  CatalogueItem(
    GymItem.tricepsMachine,
    'Triceps / dip machine',
    _machine,
    icon: 'triceps-machine',
    weights: _stack,
  ),
  CatalogueItem(
    GymItem.backExtension,
    'Back extension machine',
    _machine,
    icon: 'back-extension',
    weights: _stack,
  ),
  CatalogueItem(
    GymItem.reverseHyper,
    'Reverse hyper',
    _machine,
    icon: 'reverse-hyper',
    weights: _plates,
  ),
  CatalogueItem(
    GymItem.abCrunchMachine,
    'Ab crunch machine',
    _machine,
    icon: 'ab-crunch',
    weights: _stack,
  ),
  CatalogueItem(
    GymItem.rotaryTorso,
    'Rotary torso',
    _machine,
    icon: 'rotary-torso',
    weights: _stack,
  ),
  // Bands and suspension.
  CatalogueItem(
    GymItem.resistanceBands,
    'Resistance bands',
    _band,
    icon: 'band',
    weights: WeightKind.bands,
  ),
  CatalogueItem(
    GymItem.loopBands,
    'Loop bands',
    _band,
    icon: 'loop-band',
    weights: WeightKind.bands,
  ),
  CatalogueItem(
    GymItem.pullUpBands,
    'Pull-up assist bands',
    _band,
    icon: 'pull-up-band',
    weights: WeightKind.bands,
  ),
  CatalogueItem(
    GymItem.suspensionTrainer,
    'Suspension trainer',
    _band,
    icon: 'suspension',
  ),
  CatalogueItem(GymItem.rings, 'Gymnastic rings', _band, icon: 'rings'),
  // Cardio.
  CatalogueItem(GymItem.treadmill, 'Treadmill', _cardio, icon: 'treadmill'),
  CatalogueItem(
    GymItem.rowingMachine,
    'Rowing machine',
    _cardio,
    icon: 'rower',
  ),
  CatalogueItem(
    GymItem.stationaryBike,
    'Stationary bike',
    _cardio,
    icon: 'bike',
  ),
  CatalogueItem(
    GymItem.recumbentBike,
    'Recumbent bike',
    _cardio,
    icon: 'recumbent-bike',
  ),
  CatalogueItem(GymItem.spinBike, 'Spin bike', _cardio, icon: 'spin-bike'),
  CatalogueItem(GymItem.airBike, 'Air bike', _cardio, icon: 'air-bike'),
  CatalogueItem(GymItem.elliptical, 'Elliptical', _cardio, icon: 'elliptical'),
  CatalogueItem(
    GymItem.stairClimber,
    'Stair climber',
    _cardio,
    icon: 'stair-climber',
  ),
  CatalogueItem(GymItem.skiErg, 'Ski erg', _cardio, icon: 'ski-erg'),
  CatalogueItem(
    GymItem.armErgometer,
    'Arm ergometer',
    _cardio,
    icon: 'arm-ergometer',
  ),
  CatalogueItem(GymItem.jumpRope, 'Jump rope', _cardio, icon: 'jump-rope'),
  CatalogueItem(GymItem.pool, 'Swimming pool', _cardio, icon: 'pool'),
  // Accessories.
  CatalogueItem(GymItem.abWheel, 'Ab wheel', _more, icon: 'ab-wheel'),
  CatalogueItem(
    GymItem.stabilityBall,
    'Stability ball',
    _more,
    icon: 'stability-ball',
  ),
  CatalogueItem(GymItem.bosu, 'BOSU ball', _more, icon: 'bosu'),
  CatalogueItem(GymItem.foamRoller, 'Foam roller', _more, icon: 'foam-roller'),
  CatalogueItem(GymItem.exerciseMat, 'Exercise mat', _more, icon: 'mat'),
  CatalogueItem(GymItem.sled, 'Push sled', _more, icon: 'sled'),
  CatalogueItem(
    GymItem.battleRopes,
    'Battle ropes',
    _more,
    icon: 'battle-ropes',
  ),
  CatalogueItem(
    GymItem.climbingRope,
    'Climbing rope',
    _more,
    icon: 'climbing-rope',
  ),
  CatalogueItem(
    GymItem.stretchingStrap,
    'Stretching strap',
    _more,
    icon: 'strap',
  ),
  CatalogueItem(GymItem.parallettes, 'Parallettes', _more, icon: 'parallettes'),
  CatalogueItem(
    GymItem.handGripper,
    'Hand gripper',
    _more,
    icon: 'hand-gripper',
  ),
  CatalogueItem(
    GymItem.wristRoller,
    'Wrist roller',
    _more,
    icon: 'wrist-roller',
  ),
  CatalogueItem(GymItem.tire, 'Tire', _more, icon: 'tire'),
  CatalogueItem(
    GymItem.sledgehammer,
    'Sledgehammer',
    _more,
    icon: 'sledgehammer',
  ),
];
