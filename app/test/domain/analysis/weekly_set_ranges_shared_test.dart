import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/analysis/plan_analysis.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/profile/training_profile.dart';

import '../../support/analysis_builders.dart';

/// The cases the API's test of the weekly ranges reads too
/// (`fixtures/weekly-set-ranges.json`): the app is the reference.
final Map<String, Object?> _fixture = (jsonDecode(
  File('../fixtures/weekly-set-ranges.json').readAsStringSync(),
) as Map).cast<String, Object?>();

List<Map<String, Object?>> _list(String key) => [
  for (final entry in _fixture[key]! as List)
    (entry as Map).cast<String, Object?>(),
];

TrainingGoal _goal(Map<String, Object?> json) =>
    TrainingGoal.values.byName(json['goal']! as String);
ExperienceLevel _level(Map<String, Object?> json) =>
    ExperienceLevel.values.byName(json['level']! as String);

/// An exercise that works the muscle and no other muscle of its kind.
const _exerciseFor = {
  Muscle.chest: 'fly',
  Muscle.back: 'row',
  Muscle.quads: 'squat',
  Muscle.hamstrings: 'legcurl',
  Muscle.biceps: 'curl',
  Muscle.calves: 'calf',
};

String _stateOf(Map<String, Object?> json) {
  final muscle = json['muscle']! as String;
  final sets = json['sets']! as int;
  final week = PlanWeek(
    days: [
      PlanDay(
        id: 'a',
        // Work for another muscle keeps the week from being empty.
        routine: day('a', [
          work('reardelt', 3),
          if (sets > 0) work(_exerciseFor[muscle]!, sets),
        ]),
        position: 0,
      ),
    ],
  );
  final found =
      analyzeWeek(
        week,
        analysisExercises,
        AnalysisSettings(goal: _goal(json), level: _level(json)),
      ).findings.where(
        (f) => f.kind == CheckKind.muscleVolume && f.muscle == muscle,
      );
  if (found.isEmpty) return 'within';
  final Finding(:deviation, :status) = found.single;
  final isFar = status == CheckStatus.holdingBack;
  if (deviation == Deviation.high) return isFar ? 'farAbove' : 'above';
  return isFar ? 'farBelow' : 'below';
}

void main() {
  test('the graded muscles', () {
    expect(majorMuscles, _fixture['major']);
    expect(minorMuscles, _fixture['minor']);
  });

  for (final json in _list('standards')) {
    test('the range of ${json['goal']}, ${json['level']}', () {
      final standard = standardFor(_goal(json), _level(json));
      expect(standard.holdsBackBelow, json['holdsBackBelow']);
      for (final (muscles, key) in [
        (majorMuscles, 'major'),
        (minorMuscles, 'minor'),
      ]) {
        for (final muscle in muscles) {
          final band = standard.weeklyBandOf(muscle);
          expect([band.min, band.max], json[key], reason: muscle);
        }
      }
    });
  }

  for (final json in _list('cases')) {
    test('${json['sets']} sets of ${json['muscle']} for ${json['goal']}, '
        '${json['level']}: ${json['state']}', () {
      expect(_stateOf(json), json['state']);
    });
  }
}
