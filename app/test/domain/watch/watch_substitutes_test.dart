import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/watch/watch_substitutes.dart';

const _press = Exercise(
  id: 'press',
  name: 'Incline DB Press',
  primaryMuscles: ['Chest'],
  equipment: ['Dumbbell'],
);
const _bench = Exercise(
  id: 'bench',
  name: 'Bench Press',
  primaryMuscles: ['Chest'],
  equipment: ['Barbell'],
);
const _fly = Exercise(
  id: 'fly',
  name: 'Cable Fly',
  primaryMuscles: ['Chest'],
  equipment: ['Cable'],
);
const _curl = Exercise(
  id: 'curl',
  name: 'Curl',
  primaryMuscles: ['Biceps'],
  equipment: ['Dumbbell'],
);

void main() {
  test('the plan’s alternatives lead, then the same muscle; never itself', () {
    final offered = watchSubstitutes(
      currentId: 'press',
      original: null,
      planned: const [_fly],
      catalogue: const [_press, _bench, _fly, _curl],
      reasonText: (reason) => reason.name,
    );
    expect(offered.first.exerciseId, 'fly');
    expect(offered.first.reason, 'planned');
    final ids = offered.map((s) => s.exerciseId).toList();
    expect(ids, contains('bench'));
    expect(ids, isNot(contains('press')));
    expect(ids, isNot(contains('curl')));
    expect(ids.toSet().length, ids.length);
  });

  test('a swapped-in exercise offers the plan’s own first', () {
    final offered = watchSubstitutes(
      currentId: 'bench',
      original: _press,
      planned: const [],
      catalogue: const [_press, _bench, _fly],
      reasonText: (reason) => reason.name,
    );
    expect(offered.first.exerciseId, 'press');
    expect(offered.length, lessThanOrEqualTo(watchSubstituteCount));
  });

  test('ways on other equipment come before the same equipment', () {
    const machine = Exercise(
      id: 'machine',
      name: 'Machine Chest Press',
      primaryMuscles: ['Chest'],
      equipment: ['machine'],
    );
    const other = Exercise(
      id: 'other',
      name: 'Machine Inner Chest Press',
      primaryMuscles: ['Chest'],
      equipment: ['machine'],
    );
    const dumbbells = Exercise(
      id: 'floor',
      name: 'Dumbbell Floor Press',
      primaryMuscles: ['Chest'],
      equipment: ['dumbbell'],
    );
    final offered = watchSubstitutes(
      currentId: 'machine',
      original: null,
      planned: const [],
      catalogue: const [machine, other, dumbbells],
      reasonText: (reason) => reason.name,
    );
    expect(
      [for (final each in offered) (each.exerciseId, each.reason)],
      [('floor', 'elsewhere'), ('other', 'sameMuscle')],
    );
  });
}
