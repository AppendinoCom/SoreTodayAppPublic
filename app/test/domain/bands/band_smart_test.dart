import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/bands/band_scale.dart';
import 'package:soretoday/domain/bands/band_smart.dart';
import 'package:soretoday/domain/gym/equipment_items.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/gym/gym_fit.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';

const _pullUp = Exercise(
  id: 'pull',
  name: 'Pull-Up',
  equipment: ['pull-up-bar'],
);
const _assisted = Exercise(
  id: 'assisted',
  name: 'Band Assisted Pull-Up',
  equipment: ['band', 'pull-up-bar'],
);
const _fly = Exercise(id: 'fly', name: 'Band Reverse Fly', equipment: ['band']);
final _catalogue = {
  for (final e in [_pullUp, _assisted, _fly]) e.id: e,
};

const _bands = [
  GymBand(color: '#D94141', minKg: 7, maxKg: 16),
  GymBand(color: '#2B2B2B', minKg: 11, maxKg: 27),
];

Gym _gym({bool bands = true, List<GymBand>? listed}) => Gym(
  id: 'g',
  name: 'Home',
  equipment: {
    GymItem.pullUpBar,
    if (bands) ...{GymItem.pullUpBands, GymItem.resistanceBands},
  },
  weights: GymWeights(bands: listed),
);

Workout _workout(int day, String exerciseId, List<(String?, int)> sets) =>
    Workout(
      id: 'w$day',
      startedAt: DateTime.utc(2026, 11, day),
      exercises: [
        WorkoutExercise(
          exerciseId: exerciseId,
          sets: [
            for (final (index, (label, reps)) in sets.indexed)
              LoggedSet(
                type: SetType.working,
                index: index,
                loggedAt: DateTime.utc(2026, 11, day),
                weightText: label,
                reps: reps,
                rir: 2,
              ),
          ],
        ),
      ],
    );

final _sets = [
  for (var i = 0; i < 3; i++) PlannedSet.fromJson({'reps': '6-8'}),
];

void main() {
  test('band exercises are possible only in a gym with bands', () {
    expect(canDoIn(_fly, _gym(bands: false)), isFalse);
    expect(canDoIn(_assisted, _gym(bands: false)), isFalse);
    // Ticked but none listed is enough: bands of unknown colours.
    expect(canDoIn(_fly, _gym()), isTrue);
    expect(canDoIn(_assisted, _gym()), isTrue);
  });

  test('the assisted variant of a pull-up is found by name', () {
    expect(assistedVariantOf(_pullUp, _catalogue.values)?.id, 'assisted');
    expect(assistedVariantOf(_fly, _catalogue.values), isNull);
  });

  test('a lifter still on bands gets the assisted variant with a band', () {
    final log = [
      _workout(1, 'pull', [(null, 1), (null, 1)]),
      _workout(8, 'assisted', [('Black', 8), ('Black', 8)]),
    ];
    final result = withSmartBands(
      slots: [Slot(id: 's', exerciseId: 'pull', sets: _sets)],
      picked: [_pullUp],
      catalogue: _catalogue,
      workouts: log,
      gym: _gym(listed: _bands),
    );
    expect(result.exercises.single.id, 'assisted');
    final slot = result.slots.single;
    expect(slot.id, 's');
    expect(slot.exerciseId, 'assisted');
    expect(slot.inputMode, SetInputMode.choice);
    expect(slot.choices?.isGymBands, isTrue);
    // 8 reps at the top of 6-8 with RIR to spare: one band lighter.
    expect(slot.choices?.target, 'Red');
  });

  test('no swap without bands in the gym, or for a lifter doing pull-ups', () {
    final stuck = [
      _workout(1, 'pull', [(null, 1)]),
    ];
    final noBands = withSmartBands(
      slots: [Slot(id: 's', exerciseId: 'pull', sets: _sets)],
      picked: [_pullUp],
      catalogue: _catalogue,
      workouts: stuck,
      gym: _gym(bands: false),
    );
    expect(noBands.exercises.single.id, 'pull');
    final strong = withSmartBands(
      slots: [Slot(id: 's', exerciseId: 'pull', sets: _sets)],
      picked: [_pullUp],
      catalogue: _catalogue,
      workouts: [
        _workout(1, 'pull', [(null, 8)]),
      ],
      gym: _gym(),
    );
    expect(strong.exercises.single.id, 'pull');
    expect(strong.slots.single.inputMode, SetInputMode.numeric);
  });

  test('first time: most help for assistance, lightest band as a load', () {
    final ladder = resolveChoices(
      gymBandScale(BandRole.assistance),
      const GymWeights(bands: _bands),
    );
    expect(
      startingBand(ladder, workouts: const [], exerciseId: 'assisted'),
      'Black',
    );
    final load = resolveChoices(
      gymBandScale(BandRole.resistance),
      const GymWeights(bands: _bands),
    );
    expect(startingBand(load, workouts: const [], exerciseId: 'fly'), 'Red');
  });
}
