import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/body_weight_providers.dart';
import 'package:soretoday/data/body_weight_repository.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/domain/body_weight/body_weight.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

import '../support/test_database.dart';

WeighIn _on(String id, int day, double kilograms) =>
    WeighIn(id: id, day: CalendarDay(2026, 12, day), kilograms: kilograms);

void main() {
  late AppDatabase db;
  late BodyWeightRepository repository;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = testDatabase();
    repository = BodyWeightRepository(db);
  });
  tearDown(() => db.close());

  test('weigh-ins come oldest first and the latest is the newest', () async {
    await repository.save(_on('b', 5, 81));
    await repository.save(_on('a', 1, 82));
    expect([for (final w in await repository.all()) w.id], ['a', 'b']);
    expect((await repository.latest())?.id, 'b');
  });

  test('a weigh-in can be changed and deleted', () async {
    await repository.save(_on('a', 1, 82));
    await repository.save(_on('a', 2, 81.2));
    final only = (await repository.all()).single;
    expect((only.day, only.kilograms), (CalendarDay(2026, 12, 2), 81.2));
    await repository.delete('a');
    expect(await repository.latest(), isNull);
  });

  test('a day keeps one weigh-in: the one saved last', () async {
    await repository.save(_on('a', 3, 82));
    await repository.save(_on('b', 3, 81.6));
    final only = (await repository.all()).single;
    expect((only.id, only.kilograms), ('b', 81.6));
  });

  test('a restore adds what is new and overwrites the same day', () async {
    await repository.save(_on('a', 1, 82));
    await repository.restoreAll([_on('x', 1, 83), _on('y', 2, 82.5)]);
    expect([for (final w in await repository.all()) w.id], ['x', 'y']);
  });

  test('the latest body weight is offered to the rest of the app', () async {
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    final sub = container.listen(weighInsProvider, (_, _) {});
    addTearDown(sub.close);
    await container.read(weighInsProvider.future);
    expect(container.read(latestBodyWeightProvider), isNull);
    await repository.save(_on('a', 1, 82));
    await repository.save(_on('b', 4, 80.9));
    await pumpEventQueue();
    expect(container.read(latestBodyWeightProvider)?.kilograms, 80.9);
  });
}
