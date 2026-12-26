import '../library/movement.dart';
import '../model/exercise.dart';
import '../model/planned_set.dart';
import '../model/rep_target.dart';
import '../progression/progression_rule.dart';
import '../profile/training_profile.dart';

/// How a goal trains: reps, rest, effort and sets for the big lifts and
/// for the small ones, and how much weekly work a muscle should get.
class GoalPrescription {
  const GoalPrescription({
    required this.compoundReps,
    required this.isolationReps,
    required this.compoundRest,
    required this.isolationRest,
    required this.compoundRir,
    required this.isolationRir,
    required this.defaultSets,
    required this.maxSets,
    required this.weeklySets,
    required this.rule,
  });

  final RepTarget compoundReps;
  final RepTarget isolationReps;
  final int compoundRest;
  final int isolationRest;

  /// Target reps in reserve, used only when the lifter wants RIR.
  final int compoundRir;
  final int isolationRir;

  /// Working sets an exercise gets when the time allows, and at most.
  final int defaultSets;
  final int maxSets;

  /// Hard sets a week a trained muscle should get.
  final int weeklySets;

  /// How the weight moves from one session to the next.
  final ProgressionRule rule;
}

/// Fewest working sets of a smart workout's exercise.
const smartMinSets = 2;

/// The prescription of [goal] for a lifter of [level]: heavy, few reps
/// and long rests to get stronger; the middle range to build muscle;
/// lighter, more reps and brisk rests for fitness and fat loss. A
/// beginner does a little less, an advanced lifter a little more.
GoalPrescription prescriptionFor(TrainingGoal goal, ExperienceLevel level) {
  final base = switch (goal) {
    TrainingGoal.getStronger => const GoalPrescription(
      compoundReps: RepTarget.range(3, 6),
      isolationReps: RepTarget.range(6, 10),
      compoundRest: 180,
      isolationRest: 90,
      compoundRir: 2,
      isolationRir: 1,
      defaultSets: 3,
      maxSets: 5,
      weeklySets: 10,
      rule: ProgressionRule.linear,
    ),
    TrainingGoal.buildMuscle => const GoalPrescription(
      compoundReps: RepTarget.range(6, 10),
      isolationReps: RepTarget.range(10, 15),
      compoundRest: 120,
      isolationRest: 75,
      compoundRir: 2,
      isolationRir: 1,
      defaultSets: 3,
      maxSets: 4,
      weeklySets: 12,
      rule: ProgressionRule.doubleProgression,
    ),
    TrainingGoal.generalFitness => const GoalPrescription(
      compoundReps: RepTarget.range(8, 12),
      isolationReps: RepTarget.range(12, 15),
      compoundRest: 90,
      isolationRest: 60,
      compoundRir: 3,
      isolationRir: 2,
      defaultSets: 3,
      maxSets: 3,
      weeklySets: 8,
      rule: ProgressionRule.doubleProgression,
    ),
    TrainingGoal.loseFat => const GoalPrescription(
      compoundReps: RepTarget.range(10, 15),
      isolationReps: RepTarget.range(12, 20),
      compoundRest: 60,
      isolationRest: 45,
      compoundRir: 2,
      isolationRir: 1,
      defaultSets: 3,
      maxSets: 3,
      weeklySets: 8,
      rule: ProgressionRule.doubleProgression,
    ),
  };
  return switch (level) {
    ExperienceLevel.beginner => GoalPrescription(
      // A beginner learns the lifts with a few more reps.
      compoundReps: goal == TrainingGoal.getStronger
          ? const RepTarget.range(5, 8)
          : base.compoundReps,
      isolationReps: base.isolationReps,
      compoundRest: base.compoundRest,
      isolationRest: base.isolationRest,
      compoundRir: base.compoundRir + 1,
      isolationRir: base.isolationRir + 1,
      defaultSets: base.defaultSets,
      maxSets: base.maxSets - 1 < base.defaultSets
          ? base.defaultSets
          : base.maxSets - 1,
      weeklySets: (base.weeklySets * 0.75).round(),
      rule: base.rule,
    ),
    ExperienceLevel.intermediate => base,
    ExperienceLevel.advanced => GoalPrescription(
      compoundReps: base.compoundReps,
      isolationReps: base.isolationReps,
      compoundRest: base.compoundRest,
      isolationRest: base.isolationRest,
      compoundRir: base.compoundRir,
      isolationRir: base.isolationRir,
      defaultSets: base.defaultSets,
      maxSets: base.maxSets + 1,
      weeklySets: (base.weeklySets * 1.3).round(),
      rule: base.rule,
    ),
  };
}

/// Families of small muscles that do best with more reps whatever the
/// goal.
const _highRepFamilies = {
  MovementFamily.calfRaise,
  MovementFamily.core,
  MovementFamily.forearm,
  MovementFamily.hipIsolation,
  MovementFamily.lateralRaise,
  MovementFamily.rearFly,
};

/// One working set of [exercise] under [prescription]. Without a load to
/// add, more reps do the work. A target RIR only [withRir].
PlannedSet goalWorkingSet(
  Exercise exercise,
  GoalPrescription prescription, {
  required bool withRir,
}) {
  final family = movementOf(exercise);
  final compound = family.isCompound;
  final bodyweight = equipmentClassOf(exercise) == EquipmentClass.bodyweight;
  var reps = compound ? prescription.compoundReps : prescription.isolationReps;
  if (bodyweight && compound) {
    reps = RepTarget.range(
      reps.min! < 8 ? 8 : reps.min!,
      reps.max! < 15 ? 15 : reps.max!,
    );
  } else if (_highRepFamilies.contains(family) && reps.min! < 12) {
    reps = const RepTarget.range(12, 20);
  }
  return PlannedSet(
    reps: reps,
    restSeconds: compound
        ? prescription.compoundRest
        : prescription.isolationRest,
    rir: !withRir
        ? null
        : (compound ? prescription.compoundRir : prescription.isolationRir),
  );
}
