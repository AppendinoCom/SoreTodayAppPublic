import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/health/health_log.dart';
import 'package:soretoday/data/wellness/wellness_repository.dart';
import 'package:soretoday/data/wellness/wellness_sync.dart';
import 'package:soretoday/domain/health/health_store.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

import '../../support/fake_health_store.dart';
import '../../support/test_database.dart';

final _today = CalendarDay(2026, 12, 13);

/// A night that ended on [day]: asleep 23:00 to 07:00, with a resting
/// heart rate of [resting] that morning.
void _night(FakeHealthStore store, CalendarDay day, {double resting = 55}) {
  store
    ..sleepSamples.add(
      SleepStageSample(
        start: day.addDays(-1).at(23, 0),
        end: day.at(7, 0),
        stage: SleepStage.asleep,
        source: 'watch',
      ),
    )
    ..restingRates.add(RestingHeartRate(day.at(8, 0), resting));
}

void main() {
  late AppDatabase db;
  late FakeHealthStore store;
  late HealthLog log;
  late WellnessRepository days;
  late WellnessSync sync;
  var now = _today.at(9, 0);
  var wellnessOn = true;

  setUp(() async {
    db = testDatabase();
    store = FakeHealthStore();
    log = HealthLog(db);
    days = WellnessRepository(db);
    now = _today.at(9, 0);
    wellnessOn = true;
    sync = WellnessSync(
      store: store,
      log: log,
      days: days,
      clock: () => now,
      wellnessOn: () async => wellnessOn,
    );
    await log.enable(now);
    await log.mark(HealthRecordKind.wellnessAccess, 'on', now);
  });
  tearDown(() => db.close());

  Future<Map<String, String>> documents() async => {
    for (final row in await db.select(db.wellnessDays).get())
      row.id: row.document,
  };

  test('the first pass reads 90 days back in bounded chunks', () async {
    for (var ago = 0; ago < 100; ago++) {
      _night(store, _today.addDays(-ago));
    }
    await sync.refresh();
    final stored = await days.all();
    expect(stored, hasLength(wellnessBackfillDays));
    expect(stored.first.day, _today.addDays(1 - wellnessBackfillDays));
    expect(stored.last.day, _today);
    expect(stored.last.sleep!.asleepMinutes, 480);
    expect(await log.since(HealthRecordKind.wellnessBackfilled), isNotNull);
    for (final (from, to) in store.sleepReads) {
      expect(to.difference(from).inDays, lessThanOrEqualTo(10));
    }
  });

  test('later passes read the last 3 days and write only changes', () async {
    for (var ago = 0; ago < 10; ago++) {
      _night(store, _today.addDays(-ago));
    }
    await sync.refresh();
    final before = {
      for (final row in await db.select(db.wellnessDays).get())
        row.id: row.updatedAt,
    };
    store
      ..sleepReads.clear()
      // A watch syncs a heart rate late: yesterday changes.
      ..restingRates.add(RestingHeartRate(_today.addDays(-1).at(10, 0), 65));
    now = now.add(const Duration(hours: 1));
    await sync.refresh();
    expect(store.sleepReads, hasLength(1));
    final after = {
      for (final row in await db.select(db.wellnessDays).get())
        row.id: row.updatedAt,
    };
    final changed = [
      for (final MapEntry(:key, :value) in after.entries)
        if (value != before[key]) key,
    ];
    expect(changed, [_today.addDays(-1).toIso()]);
    expect((await days.find(_today.addDays(-1)))!.nightHr, 60);
  });

  test(
    'a device with no data writes nothing and finishes the backfill',
    () async {
      await sync.refresh();
      expect(await documents(), isEmpty);
      expect(await log.since(HealthRecordKind.wellnessBackfilled), isNotNull);
      // The next pass reads the last days only, not the 90 again.
      store.sleepReads.clear();
      await sync.refresh();
      expect(store.sleepReads, hasLength(1));
    },
  );

  test('a read failing mid-backfill leaves it unmarked; the next pass '
      'completes the history', () async {
    for (var ago = 0; ago < 100; ago++) {
      _night(store, _today.addDays(-ago));
    }
    // The store fails on stretches older than 40 days.
    final cutoff = _today.addDays(-40).at(0, 0);
    store.fails = (read, from, _) =>
        read == 'heartRates' && from.isBefore(cutoff);
    await sync.refresh();
    expect(await log.since(HealthRecordKind.wellnessBackfilled), isNull);
    final partial = await days.all();
    // The newest stretches landed whole; nothing older than the failure.
    expect(partial.first.day, _today.addDays(-34));
    expect(partial.last.day, _today);
    expect(partial, hasLength(35));

    store.fails = null;
    now = now.add(const Duration(hours: 1));
    await sync.refresh();
    final stored = await days.all();
    expect(stored, hasLength(wellnessBackfillDays));
    expect(stored.first.day, _today.addDays(1 - wellnessBackfillDays));
    expect(await log.since(HealthRecordKind.wellnessBackfilled), isNotNull);
  });

  for (final failing in ['heartRates', 'heartRateVariability']) {
    test('a failed $failing read in a refresh keeps the stored day', () async {
      _night(store, _today);
      store.hrvSamples.add(HrvSample(_today.at(3, 0), 48, HrvKind.sdnn));
      for (var minute = 0; minute < 60; minute += 5) {
        store.heartRateSamples.add(HeartRateSample(_today.at(2, minute), 50));
      }
      await sync.refresh();
      final before = await documents();
      expect(
        before[_today.toIso()],
        allOf(contains('hrv'), contains('nightHr')),
      );
      final written = (await db.select(db.wellnessDays).getSingle()).updatedAt;

      // Read as empty, the day would lose its HRV or night heart rate.
      store.fails = (read, _, _) => read == failing;
      now = now.add(const Duration(hours: 1));
      await sync.refresh();
      expect(await documents(), before);
      final row = await db.select(db.wellnessDays).getSingle();
      expect(row.updatedAt, written);
    });
  }

  test('without the wellness question asked nothing is read', () async {
    _night(store, _today);
    await log.forget(HealthRecordKind.wellnessAccess);
    await sync.refresh();
    expect(store.sleepReads, isEmpty);
    expect(await documents(), isEmpty);
  });

  test('turning health off stops reading and keeps the days', () async {
    _night(store, _today);
    await sync.refresh();
    expect(await documents(), hasLength(1));
    await log.disable();
    store
      ..sleepReads.clear()
      ..restingRates.add(RestingHeartRate(_today.at(8, 30), 70));
    await sync.refresh();
    expect(store.sleepReads, isEmpty);
    expect((await days.find(_today))!.nightHr, 55);
  });

  test('turning Wellness off stops reading and keeps the days; health '
      'stays on for workouts', () async {
    _night(store, _today);
    await sync.refresh();
    wellnessOn = false;
    store
      ..sleepReads.clear()
      ..restingRates.add(RestingHeartRate(_today.at(8, 30), 70));
    await sync.refresh();
    expect(store.sleepReads, isEmpty);
    expect((await days.find(_today))!.nightHr, 55);
    expect(await log.enabledSince(), isNotNull);
  });

  test('a day read empty does not blank a stored one', () async {
    _night(store, _today);
    await sync.refresh();
    store
      ..sleepSamples.clear()
      ..restingRates.clear();
    await sync.refresh();
    expect((await days.find(_today))!.sleep, isNotNull);
  });

  test('delete removes every stored day', () async {
    for (var ago = 0; ago < 5; ago++) {
      _night(store, _today.addDays(-ago));
    }
    await sync.refresh();
    await days.deleteAll();
    expect(await documents(), isEmpty);
  });

  test('without a health store nothing is read', () async {
    store.state = HealthAvailability.unavailable;
    _night(store, _today);
    await sync.refresh();
    expect(await documents(), isEmpty);
  });
}
