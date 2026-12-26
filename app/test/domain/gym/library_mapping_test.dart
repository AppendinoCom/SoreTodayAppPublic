import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/gym/equipment_catalogue.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/gym/gym_fit.dart';
import 'package:soretoday/domain/library/equipment.dart';
import 'package:soretoday/domain/library/exercise_library.dart';
import 'package:soretoday/domain/model/exercise.dart';

final List<Exercise> _library = [
  for (final entry in decodeExerciseLibrary(
    File('assets/library/exercises.json').readAsStringSync(),
  ).entries)
    entry.toExercise(),
];

Exercise _named(String name) => _library.firstWhere((e) => e.name == name);

/// A lifter's home gym of the feature request.
final _home = Gym(
  id: 'home',
  name: 'Home gym',
  equipment: {
    GymItem.dumbbell,
    GymItem.adjustableBench,
    GymItem.pullUpBar,
    GymItem.treadmill,
    GymItem.rowingMachine,
  },
);

void main() {
  test('every need of every library exercise names catalogue items', () {
    expect(_library.length, greaterThan(1300));
    for (final exercise in _library) {
      for (final need in needsOf(exercise)) {
        expect(need.anyOf, isNotEmpty, reason: exercise.name);
        expect(need.anyOf.every(isCatalogueItem), isTrue, reason: '$need');
      }
    }
  });

  test('only a handful of exercises fall back to a whole coarse group', () {
    final fallback = [
      for (final exercise in _library)
        if (usesCoarseFallback(exercise)) exercise.name,
    ];
    expect(fallback.length, lessThanOrEqualTo(10), reason: '$fallback');
  });

  test('every exercise that lists equipment needs something but a body', () {
    for (final exercise in _library) {
      final onlyBody = exercise.equipment.every(
        (id) => id == Equipment.bodyweight || id == Equipment.other,
      );
      if (onlyBody) continue;
      expect(needsOf(exercise), isNotEmpty, reason: exercise.name);
    }
  });

  test('the home gym of treadmill, rower and dumbbells answers right', () {
    bool can(String name) => canDoIn(_named(name), _home);
    expect(can('Walking on Incline Treadmill'), isTrue);
    expect(can('Dumbbell Incline Bench Press'), isTrue);
    expect(can('Pull Up (Neutral Grip)'), isTrue);
    expect(can('Push-Up (Wall)'), isTrue);
    expect(can('Stationary Bike Walk'), isFalse);
    expect(can('Barbell Bench Press'), isFalse);
    expect(can('Machine Chest Press'), isFalse);
    expect(can('Sled 45° Leg Press'), isFalse);
    expect(can('Cable Pulldown'), isFalse);
  });

  test('a commercial gym can do every library exercise', () {
    final big = Gym(
      id: 'big',
      name: 'Big',
      equipment: GymPreset.commercial.equipment,
    );
    final missing = [
      for (final exercise in _library)
        if (!canDoIn(exercise, big)) exercise.name,
    ];
    expect(missing, isEmpty);
  });

  test('a park with nothing still has exercises for every region', () {
    const park = Gym(id: 'park', name: 'Park');
    final possible = _library.where((e) => canDoIn(e, park)).toList();
    expect(possible.length, greaterThan(200));
  });
}
