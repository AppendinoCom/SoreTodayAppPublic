import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_catalogue.dart';
import 'package:soretoday/domain/gym/coarse_equipment.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/gym/gym_fit.dart';
import 'package:soretoday/domain/gym/substitutes.dart';
import 'package:soretoday/domain/library/exercise_library.dart';
import 'package:soretoday/domain/model/exercise.dart';

import '../../support/shared_sheets.dart';

/// The cases the web's swap shares with the app (`fixtures/substitutes.json`):
/// what stands in for an exercise of the bundled library, gym by gym.
void main() {
  final shared = sharedFixture('substitutes');
  final own = casesOf(shared, 'own').map(Exercise.fromJson).toList();
  final library = withCardioEntries(
    decodeExerciseLibrary(
      File('assets/library/exercises.json').readAsStringSync(),
    ),
  );
  final catalogue = {
    for (final entry in library.entries) entry.exerciseId: entry.toExercise(),
    for (final exercise in own) exercise.id: exercise,
  };
  List<String> idsOf(Object? list) => (list as List<Object?>? ?? []).cast();
  Gym? gymOf(Object? items) => items == null
      ? null
      : Gym(id: 'gym', name: 'Gym', equipment: gymItemsOf(idsOf(items)));

  for (final each in casesOf(shared)) {
    test('${each['of']} at ${each['at']}', () {
      final original = catalogue[each['of']]!;
      final gym = gymOf((shared['gyms']! as Map<String, Object?>)[each['at']]);
      expect(
        gym == null ? isEmpty : missingEquipment(original, gym),
        gym == null ? isNotNull : idsOf(each['missing']),
      );
      expect([
        for (final exercise in rankSubstitutes(
          original,
          catalogue.values,
          gym: gym,
          trained: idsOf(shared['trained']).toSet(),
          limit: 6,
        ))
          exercise.id,
      ], idsOf(each['best']));
    });
  }
}
