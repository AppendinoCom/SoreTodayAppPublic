import '../library/muscles.dart';
import 'cardio_modality.dart';

/// The muscles a session of each modality works, each with how much of
/// the session's load it takes, 0 to 1. The one table of what cardio does
/// to the body: the recovery model, the cardio suggestion and the week
/// planner all read it, the planners through [CardioModalityLoad.legLoad]
/// and [CardioModalityLoad.upperLoad], which are worked out from it.
///
/// The weights are our own judgement, set by two things: how much of the
/// work a muscle does, and how much of that work is impact or lowering
/// (eccentric) work, which is what leaves soreness. The quads of a run
/// outside are the yardstick (1): they push off and brake the body at
/// every step, often downhill. Against that:
///
/// * a run: calves as much as the quads (every landing), hamstrings and
///   glutes a good part, hip flexors some;
/// * a treadmill: the same muscles a bit less (0.85): a softer belt and
///   no downhill;
/// * stairs: quads and glutes (0.8), all climbing and no descent;
/// * a jump rope: the calves (0.75), the quads absorb a little;
/// * a hike: quads and glutes (0.7) for the climb and above all the
///   descent, calves for the slope;
/// * cycling outside (0.6) and the stationary bike (0.55): the quads do
///   most of a pedal stroke, the glutes some; no impact at all;
/// * an air bike: legs like a bike (0.6) and the arms push and pull too;
/// * rowing: half legs (the drive), half back (lats, mid back), the lower
///   back holds the hinge, the arms finish;
/// * an elliptical: legs without impact (0.45);
/// * a ski erg: the pull of the lats (0.6), triceps and abs, little leg;
/// * a walk: a little of everything below the hips (0.25);
/// * a swim: the lats pull (0.8), the shoulders and triceps recover the
///   arm, the trunk holds the line; the kick is a small part (0.1);
/// * another activity (football, tennis): nothing is known, so the
///   middle (0.5) on the legs.
Map<String, double> cardioMuscleProfile(CardioModality modality) =>
    _profiles[modality]!;

const _profiles = <CardioModality, Map<String, double>>{
  CardioModality.outdoorRun: {
    Muscle.quads: 1,
    Muscle.calves: 1,
    Muscle.hamstrings: 0.7,
    Muscle.glutes: 0.7,
    Muscle.hipFlexors: 0.5,
  },
  CardioModality.treadmill: {
    Muscle.quads: 0.85,
    Muscle.calves: 0.85,
    Muscle.hamstrings: 0.6,
    Muscle.glutes: 0.6,
    Muscle.hipFlexors: 0.4,
  },
  CardioModality.rowing: {
    Muscle.quads: 0.5,
    Muscle.glutes: 0.5,
    Muscle.hamstrings: 0.4,
    Muscle.lats: 0.5,
    Muscle.midBack: 0.5,
    Muscle.lowerBack: 0.4,
    Muscle.biceps: 0.3,
    Muscle.rearDelts: 0.3,
    Muscle.forearms: 0.3,
  },
  CardioModality.bike: {
    Muscle.quads: 0.55,
    Muscle.glutes: 0.35,
    Muscle.hamstrings: 0.25,
    Muscle.calves: 0.2,
  },
  CardioModality.airBike: {
    Muscle.quads: 0.6,
    Muscle.glutes: 0.35,
    Muscle.hamstrings: 0.25,
    Muscle.lats: 0.3,
    Muscle.chest: 0.3,
    Muscle.frontDelts: 0.25,
    Muscle.triceps: 0.25,
    Muscle.biceps: 0.2,
  },
  CardioModality.elliptical: {
    Muscle.quads: 0.45,
    Muscle.glutes: 0.4,
    Muscle.hamstrings: 0.3,
    Muscle.calves: 0.2,
  },
  CardioModality.stairClimber: {
    Muscle.quads: 0.8,
    Muscle.glutes: 0.8,
    Muscle.calves: 0.6,
    Muscle.hamstrings: 0.4,
  },
  CardioModality.skiErg: {
    Muscle.lats: 0.6,
    Muscle.triceps: 0.5,
    Muscle.abs: 0.5,
    Muscle.midBack: 0.3,
    Muscle.lowerBack: 0.3,
    Muscle.glutes: 0.3,
    Muscle.quads: 0.2,
    Muscle.hamstrings: 0.2,
  },
  CardioModality.jumpRope: {
    Muscle.calves: 0.75,
    Muscle.quads: 0.4,
    Muscle.hamstrings: 0.2,
    Muscle.forearms: 0.2,
  },
  CardioModality.walk: {
    Muscle.quads: 0.25,
    Muscle.calves: 0.25,
    Muscle.glutes: 0.2,
    Muscle.hamstrings: 0.15,
  },
  CardioModality.swim: {
    Muscle.lats: 0.8,
    Muscle.frontDelts: 0.5,
    Muscle.sideDelts: 0.4,
    Muscle.triceps: 0.4,
    Muscle.chest: 0.3,
    Muscle.abs: 0.3,
    Muscle.quads: 0.1,
    Muscle.hamstrings: 0.1,
    Muscle.glutes: 0.1,
  },
  CardioModality.outdoorCycle: {
    Muscle.quads: 0.6,
    Muscle.glutes: 0.4,
    Muscle.hamstrings: 0.25,
    Muscle.calves: 0.2,
  },
  CardioModality.hike: {
    Muscle.quads: 0.7,
    Muscle.glutes: 0.7,
    Muscle.calves: 0.6,
    Muscle.hamstrings: 0.4,
  },
  CardioModality.other: {
    Muscle.quads: 0.5,
    Muscle.glutes: 0.4,
    Muscle.hamstrings: 0.4,
    Muscle.calves: 0.4,
    Muscle.abs: 0.2,
  },
};

/// What the planners read of [cardioMuscleProfile]: one number for the
/// legs and one for the upper body.
extension CardioModalityLoad on CardioModality {
  /// How much a session of it takes out of the legs, 0 to 1: its most
  /// loaded leg muscle. Tired legs steer away from the high ones.
  double get legLoad => _top(this, MuscleRegion.legs);

  /// How much a session of it takes out of the back and the shoulders,
  /// 0 to 1: the most loaded of them.
  double get upperLoad => _top(this, MuscleRegion.back, MuscleRegion.shoulders);

  /// The legs carry and brake the body at every step (impact and
  /// lowering work): running, a jump rope, a walk, a hike. What leaves a
  /// muscle sorest, so it may take more out of one ([maxCardioSetsOf]).
  bool get bearsWeight => switch (this) {
    CardioModality.outdoorRun ||
    CardioModality.treadmill ||
    CardioModality.jumpRope ||
    CardioModality.walk ||
    CardioModality.hike => true,
    _ => false,
  };
}

double _top(
  CardioModality modality,
  MuscleRegion region, [
  MuscleRegion? other,
]) {
  var top = 0.0;
  for (final MapEntry(key: muscle, value: weight) in cardioMuscleProfile(
    modality,
  ).entries) {
    final at = muscleRegionOf(muscle);
    if ((at == region || at == other) && weight > top) top = weight;
  }
  return top;
}

/// The most hard sets one cardio session lays on a single muscle,
/// however long or hard it was: six (three-quarters of a muscle: about
/// three days for the quads) for what bears weight, four (half: two days)
/// for the rest. After a long run the legs want two to three days before
/// heavy lifting, after a long ride one to two.
double maxCardioSetsOf(CardioModality modality) =>
    modality.bearsWeight ? maxCardioSets : maxLowImpactCardioSets;

/// The cap of a session that bears weight; also the scale of the
/// planners' demand (1 = the most one session takes out of a muscle).
const maxCardioSets = 6.0;

/// The cap of a session without impact.
const maxLowImpactCardioSets = 4.0;
