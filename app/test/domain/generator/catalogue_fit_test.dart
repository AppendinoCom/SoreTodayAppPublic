import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/generator/adapted_day.dart';
import 'package:soretoday/domain/gym/equipment_items.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/gym/gym_fit.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/rep_target.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';

import 'smart_support.dart';

/// A gym told item by item: a bare bar with no plates and no rack, a few
/// dumbbells and a bench. The coarse "barbell" would once have let every
/// barbell lift in.
const bareBar = Gym(
  id: 'garage',
  name: 'Garage',
  equipment: {GymItem.barbell, GymItem.dumbbell, GymItem.flatBench},
);

void main() {
  final squat = named('Barbell Full Squat');

  test('a bar without plates or a rack cannot carry a squat', () {
    expect(gymFitOf(squat, bareBar), GymFit.missing);
    final loaded = Gym(
      id: 'g',
      name: 'G',
      equipment: {
        ...bareBar.equipment,
        GymItem.weightPlates,
        GymItem.squatRack,
      },
    );
    expect(gymFitOf(squat, loaded), GymFit.possible);
  });

  test('the Smart workout uses only what the gym item by item allows', () {
    for (var seed = 1; seed <= 12; seed++) {
      final workout = smart(gym: bareBar, seed: seed);
      for (final slot in workout.routine.slots) {
        final exercise = library[slot.exerciseId];
        if (exercise == null) continue; // the cardio finisher
        expect(
          gymFitOf(exercise, bareBar),
          GymFit.possible,
          reason: '${exercise.name} (seed $seed)',
        );
      }
    }
  });

  test('a program day swaps the squat in a gym with a bare bar', () {
    final day = Routine(
      id: 'd1',
      name: 'Day 1',
      slots: [
        Slot(
          id: 'a',
          exerciseId: squat.id,
          sets: const [PlannedSet(reps: RepTarget.range(6, 8))],
        ),
      ],
    );
    final adapted = adaptDayToGym(day, library, bareBar);
    expect(adapted.swaps.map((s) => s.slotId), ['a']);
    final replacement = library[adapted.routine.slots.single.exerciseId]!;
    expect(gymFitOf(replacement, bareBar), GymFit.possible);
  });
}
