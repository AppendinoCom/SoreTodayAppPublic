import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/health/health_log.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/sync/account_store.dart';
import 'package:soretoday/data/wellness/wellness_repository.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/features/wellness/readiness/readiness_providers.dart';
import 'package:soretoday/features/wellness/snapshot/snapshot_keeper.dart';

import '../../support/test_database.dart';
import '../../support/training_app.dart';
import 'readiness_harness.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  late SnapshotKeeper keeper;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => trainingNow),
      ],
    );
    keeper = SnapshotKeeper(container);
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  /// Starts as the app does, once the database holds what it should.
  Future<void> start() async {
    keeper.listen(() {});
    await pumpEventQueue();
    await keeper.run();
  }

  Future<void> synced() async {
    final account = AccountStore(db);
    await account.adopt('lifter', sendAll: false);
    await account.markSynced(trainingNow);
  }

  Future<void> readsHealth() async {
    final log = HealthLog(db);
    await log.enable(trainingNow);
    await log.mark(HealthRecordKind.wellnessAccess, 'on', trainingNow);
  }

  Future<Map<CalendarDay, Object?>> written() async => {
    for (final MapEntry(:key, :value) in (await WellnessRepository(
      db,
    ).snapshots()).entries)
      key: ?value,
  };

  test('writes the numbers the screens show, from the first day there is '
      'anything of up to today', () async {
    await wellnessOn(db);
    await watchNights(db);
    await synced();
    await readsHealth();
    await start();

    final days = await written();
    // 25 nights before today, the first workout 12 days back.
    expect(days, hasLength(26));
    final today = days[readinessToday]! as Map;
    final shown = container.read(readinessViewProvider(readinessToday));
    expect(today['readiness'], shown.readiness!.score);
    expect(today['sleep'], shown.sleep.score);
    expect((today['readinessDetails'] as Map)['line'], shown.line!.name);
  });

  test('a later check-in rewrites today alone', () async {
    await wellnessOn(db, checkIn: true);
    await watchNights(db);
    await synced();
    await readsHealth();
    await start();
    final before = await written();

    await answerToday(db, soreness: 5, rested: 1, stress: 5);
    await pumpEventQueue();
    await keeper.run();
    final after = await written();
    expect(
      (after[readinessToday]! as Map)['checkInAt'],
      trainingNow.toUtc().toIso8601String(),
    );
    final yesterday = readinessToday.addDays(-1);
    expect(before[yesterday], after[yesterday]);
  });

  test('a day an older app wrote gets what it did not say, with no new '
      'version', () async {
    await wellnessOn(db, more: {AppPrefs.keyBirthYear: 1990});
    await watchNights(db);
    await synced();
    await readsHealth();
    await start();
    final now = (await written())[readinessToday]! as Map<String, Object?>;
    expect((now['heartZones']! as Map)['from'], 'maximum');

    // As an app of before this field left it.
    final days = WellnessRepository(db);
    final sleep = {...now['sleepDetails']! as Map<String, Object?>}
      ..remove('bankNights');
    final older = {...now, 'sleepDetails': sleep}..remove('heartZones');
    await days.writeSnapshot(readinessToday, older, trainingNow);
    final stored = (await written())[readinessToday]! as Map;
    expect(stored.containsKey('heartZones'), isFalse);

    // The first pass of a run of the app goes over every day.
    await SnapshotKeeper(container).run();
    expect((await written())[readinessToday], now);
  });

  test('writes nothing with Wellness off', () async {
    await watchNights(db);
    await readsHealth();
    await synced();
    await start();
    expect(await written(), isEmpty);
  });

  test('writes nothing before the first sync', () async {
    await wellnessOn(db);
    await watchNights(db);
    await readsHealth();
    await start();
    expect(await written(), isEmpty);

    await synced();
    await keeper.run();
    expect(await written(), isNotEmpty);
  });

  test('a device that does not read the nights leaves the numbers to the '
      'one that does', () async {
    await wellnessOn(db);
    await watchNights(db);
    await synced();
    await start();
    expect(await written(), isEmpty);
  });

  test('without nights anywhere any synced device writes: check-ins and '
      'training have numbers too', () async {
    await wellnessOn(db, checkIn: true);
    await answerToday(db);
    await synced();
    await start();
    final today = (await written())[readinessToday]! as Map;
    expect(today['readiness'], isA<int>());
    expect(await WellnessRepository(db).all(), isEmpty);
  });
}
