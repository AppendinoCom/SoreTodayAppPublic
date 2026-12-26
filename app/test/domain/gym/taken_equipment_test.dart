import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/gym/equipment_catalogue.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/gym/taken_equipment.dart';
import 'package:soretoday/domain/library/equipment.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/exercise.dart';

Exercise _exercise(String name, String muscle, List<String> equipment) =>
    Exercise(
      id: name,
      name: name,
      primaryMuscles: [muscle],
      equipment: equipment,
      source: ExerciseSource.library,
    );

final _machinePress = _exercise('Machine Chest Press', Muscle.chest, [
  'machine',
]);
final _dbPress = _exercise('Dumbbell Bench Press', Muscle.chest, ['dumbbell']);
final _dbFloor = _exercise('Dumbbell Floor Press', Muscle.chest, ['dumbbell']);
final _bench = _exercise('Barbell Bench Press', Muscle.chest, ['barbell']);
final _dip = _exercise('Chest Dip', Muscle.chest, [
  'bodyweight',
  'dip-station',
]);
final _pushUp = _exercise('Push-Up', Muscle.chest, ['bodyweight']);
final _cableFly = _exercise('Cable Fly', Muscle.chest, ['cable']);
final _cablePress = _exercise('Cable Chest Press', Muscle.chest, ['cable']);
final _pulldown = _exercise('Cable Pulldown', Muscle.lats, ['cable']);
final _machinePulldown = _exercise('Machine Pulldown', Muscle.lats, [
  'machine',
]);
final _pullUp = _exercise('Pull-Up', Muscle.lats, [
  'bodyweight',
  'pull-up-bar',
]);
final _dbPullover = _exercise('Dumbbell Pullover', Muscle.lats, ['dumbbell']);
final _curl = _exercise('Dumbbell Curl', Muscle.biceps, ['dumbbell']);

final _catalogue = [
  _machinePress,
  _dbPress,
  _dbFloor,
  _bench,
  _dip,
  _pushUp,
  _cableFly,
  _cablePress,
  _pulldown,
  _machinePulldown,
  _pullUp,
  _dbPullover,
  _curl,
];

String? _taken(Exercise exercise, [Gym? gym]) =>
    switch (takenNeedOf(exercise)) {
      null => null,
      final need => shownNeed(need, gym),
    };

List<String> _instead(
  Exercise current, {
  Exercise? like,
  List<Exercise> planned = const [],
  Gym? gym,
  Set<String> trained = const {},
  Set<String> except = const {},
  int limit = takenSuggestionCount,
}) => [
  for (final exercise in substitutesElsewhere(
    current: current,
    like: like ?? current,
    catalogue: _catalogue,
    planned: planned,
    gym: gym,
    trained: trained,
    except: except,
    limit: limit,
  ))
    exercise.name,
];

void main() {
  group('what is taken', () {
    test('is the station, before the bench and the weights', () {
      expect(_taken(_machinePress), GymItem.chestPress);
      expect(_taken(_pulldown), GymItem.latPulldown);
      expect(_taken(_pullUp), GymItem.pullUpBar);
      expect(_taken(_cableFly), Equipment.cable);
      expect(_taken(_bench), GymItem.benchPressStation);
    });

    test('is the bench where dumbbells are lifted on one', () {
      expect(_taken(_dbPress), Equipment.bench);
      expect(_taken(_curl), Equipment.dumbbell);
    });

    test('is nothing for a body alone', () {
      expect(_taken(_pushUp), isNull);
      expect(_instead(_pushUp), isEmpty);
    });

    test('is named by what the gym has', () {
      const gym = Gym(
        id: 'g',
        name: 'Gym',
        equipment: {GymItem.barbell, GymItem.powerRack, GymItem.flatBench},
      );
      expect(_taken(_bench, gym), GymItem.powerRack);
    });
  });

  group('instead of it', () {
    test('nothing needs what is taken', () {
      // A fly needs two columns, a press any one: the cables go together.
      expect(
        _instead(_cableFly, limit: 20),
        isNot(contains('Cable Chest Press')),
      );
      expect(
        _instead(_machinePulldown, limit: 20),
        isNot(contains('Cable Pulldown')),
      );
    });

    test('a taken rack leaves the dumbbells on a bench', () {
      expect(_instead(_bench), contains('Dumbbell Bench Press'));
    });

    test('each exercise is done in another part of the gym', () {
      expect(_instead(_machinePress), hasLength(takenSuggestionCount));
      final offered = _instead(_machinePress, limit: 20);
      expect(
        offered.where((name) => name.startsWith('Dumbbell')),
        hasLength(1),
      );
      expect(offered.where((name) => name.startsWith('Cable')), hasLength(1));
    });

    test('a pull-up stands in for a pulldown as another pulldown does', () {
      final offered = _instead(_pulldown);
      expect(
        offered.indexOf('Pull-Up'),
        lessThan(offered.indexOf('Dumbbell Pullover')),
      );
    });

    test('the choices of the plan lead, if they need nothing taken', () {
      expect(
        _instead(_machinePress, planned: [_machinePress, _cableFly]).first,
        'Cable Fly',
      );
      expect(
        _instead(_cableFly, planned: [_cablePress, _dbFloor]).first,
        'Dumbbell Floor Press',
      );
    });

    test('what the lifter has trained comes first among alike', () {
      expect(_instead(_machinePress, trained: {_dip.id}).first, 'Chest Dip');
    });

    test('only what the gym has, and nothing left out', () {
      const home = Gym(
        id: 'home',
        name: 'Home',
        equipment: {GymItem.dumbbell, GymItem.flatBench, GymItem.dipStation},
      );
      expect(_instead(_bench, gym: home), [
        'Chest Dip',
        'Dumbbell Bench Press',
        'Push-Up',
      ]);
      expect(_instead(_bench, gym: home, except: {_dip.id}), [
        'Dumbbell Bench Press',
        'Push-Up',
      ]);
    });

    test('a swapped-in exercise is replaced like the plan’s own', () {
      // The dumbbells are taken now; the plan's machine is free again.
      final offered = _instead(
        _dbFloor,
        like: _machinePress,
        planned: [_machinePress],
      );
      expect(offered.first, 'Machine Chest Press');
      expect(offered, isNot(contains('Dumbbell Bench Press')));
    });
  });
}
