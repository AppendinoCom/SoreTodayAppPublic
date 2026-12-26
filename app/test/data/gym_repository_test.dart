import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/gym_providers.dart';
import 'package:soretoday/data/gym_repository.dart';
import 'package:soretoday/data/prefs_provider.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/library/equipment.dart';

import '../support/test_database.dart';

const _big = Gym(
  id: 'big',
  name: 'Big gym',
  equipment: {Equipment.barbell, Equipment.cable},
  note: 'Closed on Sundays',
);
const _home = Gym(id: 'home', name: 'Home', equipment: {Equipment.dumbbell});
const _park = Gym(id: 'park', name: 'Park');

List<String> _ids(List<Gym> gyms) => [for (final gym in gyms) gym.id];

void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  group('the repository', () {
    late GymRepository gyms;
    setUp(() => gyms = GymRepository(db));

    test('keeps a gym with its equipment and note', () async {
      await gyms.save(_big);
      final saved = (await gyms.all()).single;
      expect((saved.id, saved.name, saved.note), ('big', 'Big gym', _big.note));
      expect(saved.equipment, _big.items);
    });

    test('keeps the weights a gym owns', () async {
      final withWeights = _home.copyWith(
        weights: const GymWeights(dumbbells: [5, 10, 15]),
      );
      await gyms.save(withWeights);
      expect((await gyms.all()).single.weights, withWeights.weights);
    });

    test('a new gym goes last, an edited one keeps its place', () async {
      await gyms.save(_big);
      await gyms.save(_home);
      await gyms.save(_park);
      await gyms.save(_big.copyWith(name: 'Bigger', note: () => null));
      final all = await gyms.all();
      expect(_ids(all), ['big', 'home', 'park']);
      expect((all.first.name, all.first.note), ('Bigger', null));
    });

    test('gyms can be put in another order and deleted', () async {
      await gyms.restoreAll([_big, _home, _park]);
      await gyms.reorder(['park', 'big']);
      expect(_ids(await gyms.all()), ['park', 'big', 'home']);
      await gyms.delete('big');
      expect(_ids(await gyms.all()), ['park', 'home']);
    });

    test('restoring gyms that are there changes no order', () async {
      await gyms.restoreAll([_big, _home]);
      await gyms.restoreAll([_home.copyWith(name: 'Flat'), _park]);
      final all = await gyms.all();
      expect(_ids(all), ['big', 'home', 'park']);
      expect(all[1].name, 'Flat');
    });
  });

  group('the gyms of the app', () {
    late ProviderContainer container;
    var nextId = 0;

    setUp(() {
      nextId = 0;
      container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          gymIdProvider.overrideWithValue(() => 'gym-${++nextId}'),
        ],
      );
      addTearDown(container.dispose);
    });

    GymsController controller() => container.read(gymsProvider.notifier);
    Future<String?> activeId() async =>
        (await container.read(prefsProvider.future)).activeGymId;

    test('the first gym becomes the one trained at', () async {
      expect(await container.read(gymsProvider.future), isEmpty);
      expect(container.read(activeGymProvider), isNull);

      await controller().save(_big);
      await controller().save(_home);
      expect(_ids(container.read(gymsProvider).value!), ['big', 'home']);
      expect(container.read(activeGymProvider)!.id, 'big');
      expect(await activeId(), 'big');
    });

    test('another gym can be chosen, and none', () async {
      await controller().save(_big);
      await controller().save(_home);
      await controller().setActive('home');
      expect(container.read(activeGymProvider)!.id, 'home');
      await controller().setActive(null);
      expect(container.read(activeGymProvider), isNull);
      expect(await activeId(), isNull);
    });

    test('a copy gets its own id and name', () async {
      await controller().save(_big);
      final copy = await controller().duplicate(_big, name: 'Big gym 2');
      expect((copy.id, copy.name), ('gym-1', 'Big gym 2'));
      expect(copy.equipment, _big.equipment);
      expect(_ids(container.read(gymsProvider).value!), ['big', 'gym-1']);
      expect(container.read(activeGymProvider)!.id, 'big');
    });

    test('deleting the gym trained at moves on to the next', () async {
      await controller().save(_big);
      await controller().save(_home);
      await controller().delete('big');
      expect(container.read(activeGymProvider)!.id, 'home');
      await controller().delete('home');
      expect(container.read(activeGymProvider), isNull);
      expect(await activeId(), isNull);
    });

    test('a draft is not saved', () async {
      final draft = controller().draft(name: 'New');
      expect(draft.id, 'gym-1');
      expect(await container.read(gymsProvider.future), isEmpty);
    });
  });
}
