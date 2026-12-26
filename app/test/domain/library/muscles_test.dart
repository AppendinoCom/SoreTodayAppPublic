import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/library/equipment.dart';
import 'package:soretoday/domain/library/muscles.dart';

void main() {
  test('a muscle is the same however it is written', () {
    expect(canonicalMuscle('side-delts'), Muscle.sideDelts);
    expect(canonicalMuscle(' lower back '), Muscle.lowerBack);
    expect(canonicalMuscle('Weak Point '), 'Weak Point');
  });

  test('every muscle of the vocabulary has a region and is there once', () {
    expect(muscleVocabulary.toSet(), hasLength(muscleVocabulary.length));
    expect(muscleRegionOf(Muscle.lats), MuscleRegion.back);
    expect(muscleRegionOf(Muscle.obliques), MuscleRegion.core);
    expect(muscleRegionOf(Muscle.hipFlexors), MuscleRegion.legs);
    expect(muscleRegionOf('Weak Point'), MuscleRegion.other);
  });

  test('a whole region finds its muscles, a muscle only itself', () {
    expect(muscleMatches(Muscle.back, Muscle.lats), isTrue);
    expect(muscleMatches(Muscle.back, Muscle.back), isTrue);
    expect(muscleMatches(Muscle.lats, Muscle.back), isFalse);
    expect(muscleMatches(Muscle.shoulders, Muscle.rearDelts), isTrue);
    expect(muscleMatches(Muscle.legs, Muscle.calves), isTrue);
    expect(muscleMatches(Muscle.biceps, Muscle.triceps), isFalse);
    expect(muscleMatches('chest', Muscle.chest), isTrue);
    expect(muscleMatches('Weak Point', 'weak point'), isTrue);
  });

  test('the equipment ids are unique', () {
    expect(Equipment.all.toSet(), hasLength(Equipment.all.length));
    expect(Equipment.isKnown(Equipment.sledMachine), isTrue);
    expect(Equipment.isKnown('dip-bars'), isFalse);
  });
}
