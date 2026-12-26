import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/db/gym_catalogue_migration.dart';
import 'package:soretoday/data/gym_repository.dart';
import 'package:soretoday/domain/gym/equipment_catalogue.dart';
import 'package:soretoday/domain/gym/gym.dart';

import '../support/schema_v11.dart';
import '../support/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = databaseOfSchema11(
      rows: [
        'INSERT INTO gyms (id, name, equipment, position, note) VALUES '
            '(\'old\', \'Old gym\', '
            '\'["barbell","dumbbell","machine","cardio-machine","bench"]\', '
            "0, 'Closes at ten')",
        'INSERT INTO gyms (id, name, equipment, position) VALUES '
            "('park', 'Park', '[]', 1)",
      ],
    );
  });
  tearDown(() => db.close());

  test('gyms of before the catalogue get catalogue items', () async {
    final gyms = await GymRepository(db).all();
    final old = gyms.first;
    expect((old.id, old.name, old.note), ('old', 'Old gym', 'Closes at ten'));
    expect(
      old.equipment,
      containsAll([
        GymItem.barbell,
        GymItem.weightPlates,
        GymItem.squatRack,
        GymItem.dumbbell,
        GymItem.legPress,
        GymItem.chestPress,
        GymItem.treadmill,
        GymItem.rowingMachine,
        GymItem.flatBench,
        GymItem.adjustableBench,
      ]),
    );
    expect(old.equipment.every(isCatalogueItem), isTrue);
    expect(old.weights.isUnsaid, isTrue);
    expect(gyms.last.equipment, isEmpty);
  });

  test('the stored list itself holds catalogue ids only', () async {
    final row = await db
        .customSelect("SELECT equipment, weights FROM gyms WHERE id = 'old'")
        .getSingle();
    expect(row.read<String>('equipment'), isNot(contains('"machine"')));
    expect(row.read<String>('equipment'), contains('"leg-press"'));
    expect(row.readNullable<String>('weights'), isNull);
  });

  test('weights saved after the upgrade come back', () async {
    final gyms = GymRepository(db);
    final old = (await gyms.all()).first;
    const weights = GymWeights(dumbbells: [10, 12.5], kettlebells: [16]);
    await gyms.save(old.copyWith(weights: weights));
    expect((await gyms.all()).first.weights, weights);
  });

  test('an upgrade from before sync queues nothing', () async {
    final logged = await db
        .customSelect(
          "SELECT row_id FROM sync_outbox WHERE collection = 'gyms'",
        )
        .get();
    expect(logged, isEmpty);
  });

  group('on a device that kept sync records', () {
    late AppDatabase current;
    setUp(() async {
      current = testDatabase();
      await current.customStatement(
        'INSERT INTO gyms (id, name, equipment, position) VALUES '
        '(\'g\', \'Garage\', \'["bench"]\', 0)',
      );
      await current.customStatement('DELETE FROM sync_outbox');
    });
    tearDown(() => current.close());

    Future<Set<String>> queued() async => {
      for (final row
          in await current
              .customSelect(
                "SELECT row_id FROM sync_outbox WHERE collection = 'gyms'",
              )
              .get())
        row.read<String>('row_id'),
    };

    test('the rewritten gyms are queued for the account', () async {
      await migrateGymsToCatalogue(current, logged: true);
      expect(await queued(), {'g'});
      expect((await GymRepository(current).all()).single.equipment, {
        GymItem.flatBench,
        GymItem.adjustableBench,
      });
    });

    test('without sync records nothing is queued', () async {
      await migrateGymsToCatalogue(current, logged: false);
      expect(await queued(), isEmpty);
    });
  });
}
