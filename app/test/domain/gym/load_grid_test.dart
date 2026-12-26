import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/gym/equipment_catalogue.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/gym/gym_loads.dart';
import 'package:soretoday/domain/gym/load_grid.dart';
import 'package:soretoday/domain/library/equipment.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/tips/weight_tips.dart';

import '../tips/tips_support.dart';

void main() {
  const curl = Exercise(
    id: 'curl',
    name: 'Dumbbell Curl',
    equipment: [Equipment.dumbbell],
  );
  const home = Gym(
    id: 'home',
    name: 'Home',
    equipment: {GymItem.dumbbell, GymItem.treadmill},
    weights: GymWeights(dumbbells: [4, 8, 12]),
  );
  const prefs = AppPrefs();

  group('the load grid of a gym', () {
    test('rounds to the dumbbells the gym has', () {
      final grid = loadGridFor(home, prefs)(curl);
      expect(grid.nearest(9), 8);
      expect(grid.above(8), 12);
      expect(grid.below(8), 4);
      expect(grid.below(4), isNull);
      expect(grid.above(12), 12);
    });

    test('without a gym rounds to steps of the unit', () {
      final grid = loadGridFor(null, prefs)(curl);
      expect(grid.nearest(9), 10);
      expect(grid.above(8), 10);
    });
  });

  test('weight tips in a gym name only weights it has', () {
    final tips = suggestSlot(
      slot: Slot(
        id: 'd1.curl',
        exerciseId: 'curl',
        sets: [warm(), work('8-10'), work('8-10')],
      ),
      prefs: prefs,
      now: now,
      history: lastTime([(9, 10), (9, 10)]),
      steps: weightStepsFor(curl, home),
    );
    final weights = [
      for (final tip in tips.sets)
        if (tip?.weight != null) tip!.weight!,
    ];
    expect(weights, isNotEmpty);
    expect(weights.every((w) => const [4.0, 8.0, 12.0].contains(w)), isTrue);
    expect(tips.of(SetType.working, 0)!.weight, 12);
  });
}
