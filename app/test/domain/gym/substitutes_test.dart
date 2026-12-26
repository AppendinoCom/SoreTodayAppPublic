import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/gym/equipment_catalogue.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/gym/substitutes.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/slot.dart';

Exercise _exercise(
  String name,
  String muscle,
  List<String> equipment, {
  bool isArchived = false,
  SetInputMode? input,
}) => Exercise(
  id: name,
  name: name,
  primaryMuscles: [muscle],
  equipment: equipment,
  isArchived: isArchived,
  inputMode: input,
  source: ExerciseSource.library,
);

final _bench = _exercise('Barbell Bench Press', Muscle.chest, ['barbell']);
final _catalogue = [
  _bench,
  _exercise('Dumbbell Bench Press', Muscle.chest, ['dumbbell']),
  _exercise('Machine Chest Press', Muscle.chest, ['machine']),
  _exercise('Push-Up', Muscle.chest, ['bodyweight']),
  _exercise('Dumbbell Fly', Muscle.chest, ['dumbbell']),
  _exercise('Cable Crossover', Muscle.chest, ['cable']),
  _exercise('Chest Stretch', Muscle.chest, [
    'bodyweight',
  ], input: SetInputMode.time),
  _exercise('Old Chest Press', Muscle.chest, ['dumbbell'], isArchived: true),
  _exercise('Barbell Curl', Muscle.biceps, ['barbell']),
];

const _home = Gym(
  id: 'home',
  name: 'Home',
  equipment: {GymItem.dumbbell, GymItem.flatBench},
);

List<String> _names(List<Exercise> exercises) => [
  for (final exercise in exercises) exercise.name,
];

void main() {
  test('substitutes train the same primary muscle', () {
    final names = _names(rankSubstitutes(_bench, _catalogue));
    expect(names, isNot(contains('Barbell Curl')));
    expect(names, isNot(contains('Barbell Bench Press')));
    expect(names, contains('Dumbbell Fly'));
  });

  test('the same movement leads, the same kind of load next', () {
    final names = _names(rankSubstitutes(_bench, _catalogue));
    expect(names.first, 'Dumbbell Bench Press');
    expect(
      names.indexOf('Machine Chest Press'),
      lessThan(names.indexOf('Dumbbell Fly')),
    );
  });

  test('only what the gym allows is offered', () {
    final names = _names(rankSubstitutes(_bench, _catalogue, gym: _home));
    expect(names, containsAll(['Dumbbell Bench Press', 'Push-Up']));
    expect(names, isNot(contains('Machine Chest Press')));
    expect(names, isNot(contains('Cable Crossover')));
  });

  test('an exercise trained before moves up', () {
    final plain = _names(rankSubstitutes(_bench, _catalogue));
    final known = _names(
      rankSubstitutes(_bench, _catalogue, trained: {'Push-Up'}),
    );
    expect(known.indexOf('Push-Up'), lessThan(plain.indexOf('Push-Up')));
  });

  test('deleted exercises and stretches are never offered', () {
    final names = _names(rankSubstitutes(_bench, _catalogue));
    expect(names, isNot(contains('Old Chest Press')));
    expect(names, isNot(contains('Chest Stretch')));
  });

  test('the list can be cut short and told what to leave out', () {
    final best = rankSubstitutes(
      _bench,
      _catalogue,
      except: {'Dumbbell Bench Press'},
      limit: 2,
    );
    expect(best, hasLength(2));
    expect(_names(best), isNot(contains('Dumbbell Bench Press')));
  });

  test('a region name shares its muscles', () {
    final row = _exercise('Row', Muscle.back, ['barbell']);
    final pulldown = _exercise('Pulldown', Muscle.lats, ['cable']);
    expect(sharesPrimaryMuscle(row, pulldown), isTrue);
    expect(sharesPrimaryMuscle(pulldown, _bench), isFalse);
  });
}
