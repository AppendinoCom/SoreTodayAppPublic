import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/profile/training_profile.dart';
import 'package:soretoday/domain/stats/progress_layout.dart';

void main() {
  test('every goal shows all three groups once', () {
    for (final goal in [...TrainingGoal.values, null]) {
      final groups = progressGroupsFor(goal);
      expect(groups.toSet(), ProgressGroup.values.toSet(), reason: '$goal');
      expect(groups, hasLength(ProgressGroup.values.length));
    }
  });

  test('the group that answers the goal comes first', () {
    expect(progressGroupsFor(TrainingGoal.buildMuscle), [
      ProgressGroup.strength,
      ProgressGroup.body,
      ProgressGroup.cardio,
    ]);
    expect(progressGroupsFor(TrainingGoal.getStronger), [
      ProgressGroup.strength,
      ProgressGroup.body,
      ProgressGroup.cardio,
    ]);
    expect(progressGroupsFor(TrainingGoal.loseFat), [
      ProgressGroup.body,
      ProgressGroup.strength,
      ProgressGroup.cardio,
    ]);
    expect(progressGroupsFor(TrainingGoal.generalFitness), [
      ProgressGroup.cardio,
      ProgressGroup.strength,
      ProgressGroup.body,
    ]);
    expect(progressGroupsFor(null), [
      ProgressGroup.strength,
      ProgressGroup.body,
      ProgressGroup.cardio,
    ]);
  });
}
