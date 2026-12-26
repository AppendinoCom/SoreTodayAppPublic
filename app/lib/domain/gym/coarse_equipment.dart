import '../library/equipment.dart';
import 'equipment_catalogue.dart';

/// How the coarse equipment vocabulary (`domain/library/equipment.dart`)
/// relates to the detailed catalogue.
///
/// Two directions, kept apart on purpose:
/// - an *exercise* that lists a coarse value needs any one of the items in
///   [coarseNeedItems] (a "machine" exercise the rules cannot place can be
///   done on any machine);
/// - a *gym* stored with coarse values (saved before the catalogue, or
///   sent by an older app) is read as the items in [_legacyGymItems]; when
///   the database is upgraded, [migrateGymEquipment] also adds what a
///   coarse value took for granted (a gym that "had a barbell" has plates
///   and a rack to use it).

const _bench = {
  GymItem.flatBench,
  GymItem.adjustableBench,
  GymItem.inclineBench,
  GymItem.declineBench,
  GymItem.benchPressStation,
};

/// The cable columns any single-handle cable exercise can be done on.
const cableColumns = {
  GymItem.dualCable,
  GymItem.cableCrossover,
  GymItem.singleCable,
};

/// The items an exercise that lists a coarse value can be done with, any
/// one of them. A coarse value that is also an item (`dumbbell`) is
/// itself in its set.
final Map<String, Set<String>> coarseNeedItems = {
  Equipment.barbell: {GymItem.barbell},
  Equipment.dumbbell: {
    GymItem.dumbbell,
    GymItem.adjustableDumbbells,
    GymItem.dumbbellHandles,
  },
  Equipment.kettlebell: {GymItem.kettlebell},
  Equipment.ezBar: {GymItem.ezBar},
  Equipment.trapBar: {GymItem.trapBar},
  Equipment.cable: {
    ...cableColumns,
    GymItem.latPulldown,
    GymItem.seatedCableRow,
  },
  Equipment.machine: {
    for (final item in itemsOf(EquipmentCategory.machines)) item.id,
  },
  Equipment.smithMachine: {GymItem.smithMachine},
  Equipment.sledMachine: {
    GymItem.legPress,
    GymItem.hackSquat,
    GymItem.pendulumSquat,
  },
  Equipment.band: {
    GymItem.resistanceBands,
    GymItem.loopBands,
    GymItem.pullUpBands,
  },
  Equipment.pullUpBar: {GymItem.pullUpBar},
  Equipment.dipStation: {GymItem.dipStation, GymItem.captainsChair},
  Equipment.bench: _bench,
  Equipment.addedWeight: {
    GymItem.weightPlates,
    GymItem.dumbbell,
    GymItem.adjustableDumbbells,
    GymItem.kettlebell,
    GymItem.weightVest,
    GymItem.dipBelt,
  },
  Equipment.stabilityBall: {GymItem.stabilityBall},
  Equipment.medicineBall: {GymItem.medicineBall, GymItem.slamBall},
  Equipment.bosu: {GymItem.bosu},
  Equipment.foamRoller: {GymItem.foamRoller},
  Equipment.abWheel: {GymItem.abWheel},
  Equipment.rope: {
    GymItem.jumpRope,
    GymItem.battleRopes,
    GymItem.climbingRope,
    GymItem.stretchingStrap,
  },
  Equipment.cardioMachine: {
    for (final item in itemsOf(EquipmentCategory.cardio))
      if (item.id != GymItem.jumpRope) item.id,
  },
};

/// What a gym stored with a coarse group value is read as having.
final Map<String, Set<String>> _legacyGymItems = {
  Equipment.cable: {
    ...cableColumns,
    GymItem.latPulldown,
    GymItem.seatedCableRow,
  },
  Equipment.machine: coarseNeedItems[Equipment.machine]!,
  Equipment.sledMachine: {GymItem.legPress, GymItem.hackSquat},
  Equipment.band: {GymItem.resistanceBands, GymItem.loopBands},
  Equipment.bench: {GymItem.flatBench, GymItem.adjustableBench},
  Equipment.addedWeight: {GymItem.weightPlates, GymItem.dipBelt},
  Equipment.rope: {GymItem.jumpRope},
  Equipment.cardioMachine: {
    GymItem.treadmill,
    GymItem.stationaryBike,
    GymItem.elliptical,
    GymItem.rowingMachine,
  },
};

/// The coarse values that are not items of the catalogue themselves and
/// stand for a group of items.
final Set<String> coarseGroups = {
  for (final id in Equipment.all)
    if (!isCatalogueItem(id) &&
        id != Equipment.bodyweight &&
        id != Equipment.other)
      id,
};

/// The catalogue items of a gym's stored equipment: catalogue ids as they
/// are, coarse values of a gym saved before the catalogue as the items
/// they stand for, anything unknown dropped (such as `outdoor-running`,
/// an item every gym once had, now no gym's).
Set<String> gymItemsOf(Iterable<String> stored) => {
  for (final id in stored)
    ...?_legacyGymItems[id] ?? (isCatalogueItem(id) ? {id} : null),
};

/// What a coarse value that is also an item took for granted in a gym
/// saved before the catalogue.
const _legacyExtras = {
  Equipment.barbell: {GymItem.weightPlates, GymItem.squatRack},
};

/// The equipment of a gym saved before the catalogue, as catalogue items:
/// [gymItemsOf] plus what a coarse value took for granted. Only for data
/// known to be that old (the database upgrade to schema 14): a gym of the
/// catalogue may have a barbell and no rack.
Set<String> migrateGymEquipment(Iterable<String> stored) => {
  ...gymItemsOf(stored),
  for (final id in stored) ...?_legacyExtras[id],
};
