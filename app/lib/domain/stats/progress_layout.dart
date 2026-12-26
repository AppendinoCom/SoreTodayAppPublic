import '../profile/training_profile.dart';

/// A group of the Progress overview, opening a page of its cards.
enum ProgressGroup { strength, body, cardio }

/// The groups of the overview for [goal], the one that answers it first.
List<ProgressGroup> progressGroupsFor(TrainingGoal? goal) => switch (goal) {
  TrainingGoal.loseFat => const [
    ProgressGroup.body,
    ProgressGroup.strength,
    ProgressGroup.cardio,
  ],
  TrainingGoal.generalFitness => const [
    ProgressGroup.cardio,
    ProgressGroup.strength,
    ProgressGroup.body,
  ],
  TrainingGoal.buildMuscle || TrainingGoal.getStronger || null => const [
    ProgressGroup.strength,
    ProgressGroup.body,
    ProgressGroup.cardio,
  ],
};
