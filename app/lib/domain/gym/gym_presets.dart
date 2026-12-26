import 'equipment_catalogue.dart';

/// A ready-made equipment list to start a new gym from.
enum GymPreset {
  /// A large commercial gym: everything.
  commercial,

  /// A home gym: dumbbells, a bench, a pull-up bar, bands.
  home,

  /// A hotel gym: light dumbbells, a bench and a few cardio machines.
  hotel,

  /// Nothing but the lifter's own body.
  bodyweight,

  /// A park: bars to hang and dip from, a bench.
  outdoors;

  Set<String> get equipment => switch (this) {
    GymPreset.commercial => {for (final item in equipmentCatalogue) item.id},
    GymPreset.home => const {
      GymItem.adjustableDumbbells,
      GymItem.adjustableBench,
      GymItem.pullUpBar,
      GymItem.resistanceBands,
      GymItem.loopBands,
      GymItem.exerciseMat,
      GymItem.foamRoller,
      GymItem.jumpRope,
    },
    GymPreset.hotel => const {
      GymItem.dumbbell,
      GymItem.adjustableBench,
      GymItem.stabilityBall,
      GymItem.exerciseMat,
      GymItem.treadmill,
      GymItem.stationaryBike,
      GymItem.elliptical,
    },
    GymPreset.bodyweight => const {GymItem.exerciseMat},
    GymPreset.outdoors => const {
      GymItem.pullUpBar,
      GymItem.dipStation,
      GymItem.parallettes,
      GymItem.flatBench,
      GymItem.stepPlatform,
    },
  };
}
