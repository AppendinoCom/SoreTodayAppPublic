import '../library/muscles.dart';
import '../profile/training_profile.dart';
import 'analysis_status.dart';

/// The muscles a plan is graded on. The big ones carry a plan; the small
/// ones also grow from the big lifts, so they get a lower floor and never
/// hold a plan back on their own. The back is graded whole ([Muscle.back]:
/// a set of rows or pulldowns is a back set), as exercises split it into
/// lats and mid back unevenly. The glutes count with the small ones: the
/// squats and hinges that train them often leave them out of their
/// muscles.
const majorMuscles = [
  Muscle.chest,
  Muscle.back,
  Muscle.quads,
  Muscle.hamstrings,
];

const minorMuscles = [
  Muscle.glutes,
  Muscle.sideDelts,
  Muscle.rearDelts,
  Muscle.biceps,
  Muscle.triceps,
  Muscle.calves,
  Muscle.abs,
];

/// Every graded muscle, big ones first.
const gradedMuscles = [...majorMuscles, ...minorMuscles];

/// Muscles slow enough to recover that training them hard on two days in
/// a row is worth a look.
const slowMuscles = {
  Muscle.chest,
  Muscle.back,
  Muscle.quads,
  Muscle.hamstrings,
  Muscle.glutes,
  Muscle.lowerBack,
};

/// What a goal and a level ask of a plan. Our own numbers, from the
/// research summarised in the report (docs: plan analysis): muscle growth
/// keeps rising up to about 10 to 20 weekly sets a muscle and stalls past
/// about 11 sets of one muscle in a session; strength flattens past about
/// 4 direct sets of a lift a week and likes it trained more than once.
class PlanStandard {
  const PlanStandard({
    required this.weeklySets,
    required this.holdsBackBelow,
    required this.minorFloorShare,
    required this.minDaysPerMuscle,
    required this.sessionMuscleCap,
    required this.sessionWorkSets,
    required this.gradesKeyLifts,
    required this.keyLiftSets,
    required this.keyLiftDays,
    required this.maxHeavyShare,
    required this.minHeavyShare,
  });

  /// Weekly work sets a big muscle should get.
  final Band weeklySets;

  /// Weekly sets under which a big muscle gets too little to grow well:
  /// below this the plan holds the lifter back, between it and the band
  /// it is worth a look.
  final double holdsBackBelow;

  /// The share of [weeklySets]' floor a small muscle should reach.
  final double minorFloorShare;

  /// Days a week a big muscle should be trained on.
  final int minDaysPerMuscle;

  /// Sets of one muscle in one session past which more does little.
  final double sessionMuscleCap;

  /// Work sets in a session past which it gets long and sloppy.
  final double sessionWorkSets;

  /// Grades the main lifts ahead of muscle volume, and muscle volume only
  /// up to "worth a look".
  final bool gradesKeyLifts;

  /// Direct weekly sets of a main lift, and days a week it is trained.
  final double keyLiftSets;
  final int keyLiftDays;

  /// Share of working sets of five reps or fewer past which a plan is
  /// too heavy for its goal; `null` for no ceiling.
  final double? maxHeavyShare;

  /// Share of the compound lifts' sets that should be heavy; `null` for
  /// none. A beginner gets stronger on moderate reps too.
  final double? minHeavyShare;

  /// The weekly band of [muscle]: the big muscles' band, a lower floor for
  /// a small one.
  Band weeklyBandOf(String muscle) {
    if (majorMuscles.contains(muscle)) return weeklySets;
    final floor = (weeklySets.min! * minorFloorShare).roundToDouble();
    return Band(floor, weeklySets.max);
  }
}

/// The standards of [goal] at [level]. One table, so another goal is one
/// more row.
PlanStandard standardFor(TrainingGoal goal, ExperienceLevel level) =>
    _table[goal]![level]!;

const _hypertrophy = {
  ExperienceLevel.beginner: PlanStandard(
    weeklySets: Band(8, 16),
    holdsBackBelow: 3,
    minorFloorShare: 0.5,
    minDaysPerMuscle: 2,
    sessionMuscleCap: 10,
    sessionWorkSets: 22,
    gradesKeyLifts: false,
    keyLiftSets: 0,
    keyLiftDays: 0,
    maxHeavyShare: 0.5,
    minHeavyShare: null,
  ),
  ExperienceLevel.intermediate: PlanStandard(
    weeklySets: Band(10, 20),
    holdsBackBelow: 4,
    minorFloorShare: 0.5,
    minDaysPerMuscle: 2,
    sessionMuscleCap: 11,
    sessionWorkSets: 26,
    gradesKeyLifts: false,
    keyLiftSets: 0,
    keyLiftDays: 0,
    maxHeavyShare: 0.5,
    minHeavyShare: null,
  ),
  ExperienceLevel.advanced: PlanStandard(
    weeklySets: Band(12, 24),
    holdsBackBelow: 5,
    minorFloorShare: 0.5,
    minDaysPerMuscle: 2,
    sessionMuscleCap: 12,
    sessionWorkSets: 30,
    gradesKeyLifts: false,
    keyLiftSets: 0,
    keyLiftDays: 0,
    maxHeavyShare: 0.5,
    minHeavyShare: null,
  ),
};

const _strength = {
  ExperienceLevel.beginner: PlanStandard(
    weeklySets: Band(4, 14),
    holdsBackBelow: 2,
    minorFloorShare: 0.5,
    minDaysPerMuscle: 1,
    sessionMuscleCap: 10,
    sessionWorkSets: 20,
    gradesKeyLifts: true,
    keyLiftSets: 3,
    keyLiftDays: 2,
    maxHeavyShare: null,
    minHeavyShare: null,
  ),
  ExperienceLevel.intermediate: PlanStandard(
    weeklySets: Band(6, 16),
    holdsBackBelow: 2,
    minorFloorShare: 0.5,
    minDaysPerMuscle: 1,
    sessionMuscleCap: 11,
    sessionWorkSets: 24,
    gradesKeyLifts: true,
    keyLiftSets: 4,
    keyLiftDays: 2,
    maxHeavyShare: null,
    minHeavyShare: 0.25,
  ),
  ExperienceLevel.advanced: PlanStandard(
    weeklySets: Band(8, 18),
    holdsBackBelow: 3,
    minorFloorShare: 0.5,
    minDaysPerMuscle: 1,
    sessionMuscleCap: 12,
    sessionWorkSets: 28,
    gradesKeyLifts: true,
    keyLiftSets: 5,
    keyLiftDays: 2,
    maxHeavyShare: null,
    minHeavyShare: 0.3,
  ),
};

const _fitness = {
  ExperienceLevel.beginner: PlanStandard(
    weeklySets: Band(4, 12),
    holdsBackBelow: 2,
    minorFloorShare: 0.5,
    minDaysPerMuscle: 1,
    sessionMuscleCap: 8,
    sessionWorkSets: 18,
    gradesKeyLifts: false,
    keyLiftSets: 0,
    keyLiftDays: 0,
    maxHeavyShare: 0.4,
    minHeavyShare: null,
  ),
  ExperienceLevel.intermediate: PlanStandard(
    weeklySets: Band(6, 16),
    holdsBackBelow: 3,
    minorFloorShare: 0.5,
    minDaysPerMuscle: 2,
    sessionMuscleCap: 10,
    sessionWorkSets: 22,
    gradesKeyLifts: false,
    keyLiftSets: 0,
    keyLiftDays: 0,
    maxHeavyShare: 0.4,
    minHeavyShare: null,
  ),
  ExperienceLevel.advanced: PlanStandard(
    weeklySets: Band(8, 18),
    holdsBackBelow: 4,
    minorFloorShare: 0.5,
    minDaysPerMuscle: 2,
    sessionMuscleCap: 11,
    sessionWorkSets: 26,
    gradesKeyLifts: false,
    keyLiftSets: 0,
    keyLiftDays: 0,
    maxHeavyShare: 0.4,
    minHeavyShare: null,
  ),
};

/// Losing fat keeps the muscle with somewhat less volume than building
/// it; the same table as general fitness for now, kept apart so it can
/// change on its own.
final _table = {
  TrainingGoal.buildMuscle: _hypertrophy,
  TrainingGoal.getStronger: _strength,
  TrainingGoal.generalFitness: _fitness,
  TrainingGoal.loseFat: _fitness,
};
