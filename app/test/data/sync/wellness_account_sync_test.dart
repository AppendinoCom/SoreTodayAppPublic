import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/wellness/check_in_repository.dart';
import 'package:soretoday/data/wellness/wellness_repository.dart';
import 'package:soretoday/data/wellness/wellness_snapshots.dart';
import 'package:soretoday/domain/sync/sync_collection.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/score_snapshot.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';

import '../../support/fake_sync_server.dart';
import '../../support/snapshot_lifter.dart';
import '../../support/sync_devices.dart';

// Made-up values only: no real lifter's health data in tests.
final _day = CalendarDay(2026, 12, 13);
final _t0 = DateTime.utc(2026, 12, 13, 8);

WellnessDay _signals({double hrv = 42.5}) => WellnessDay(
  day: _day,
  hrv: hrv,
  hrvKind: HrvKind.sdnn,
  nightHr: 53,
  restingKind: RestingKind.night,
);

final _checkIn = CheckIn(
  day: _day,
  soreness: 2,
  rested: 4,
  stress: 1,
  answeredAt: DateTime.utc(2026, 12, 13, 7),
);

void main() {
  late FakeSyncServer server;
  late TestDevice phone;
  late TestDevice tablet;

  setUp(() async {
    server = FakeSyncServer(now: () => DateTime.utc(2030));
    phone = TestDevice(server);
    tablet = TestDevice(server);
    await phone.signIn();
    await tablet.signIn();
  });
  tearDown(() async {
    await phone.close();
    await tablet.close();
  });

  Future<List<String>> queued(TestDevice device) async => [
    for (final entry in await device.store.outbox())
      if (entry.collection == SyncCollection.wellnessDays) entry.id,
  ];

  test('a changed day is queued once and goes up with its day', () async {
    final days = WellnessRepository(phone.db);
    expect(await days.put(_signals(), _t0), isTrue);
    expect(await days.put(_signals(hrv: 44.5), _t0), isTrue);
    expect(await days.put(_signals(hrv: 44.5), _t0), isFalse);
    expect(await queued(phone), ['2026-12-13']);

    await phone.sync();
    expect(await queued(phone), isEmpty);
    final stored = server.live(SyncCollection.wellnessDays, '2026-12-13');
    expect(stored!['day'], '2026-12-13');
    expect(stored['document'], _signals(hrv: 44.5).toJson());
  });

  test('a day and a check-in pulled from another device land as they '
      'were, and nothing goes back up', () async {
    await WellnessRepository(phone.db).put(_signals(), _t0);
    await CheckInRepository(phone.db).save(_checkIn);
    await phone.sync();

    expect(await tablet.sync(), isTrue);
    final day = await WellnessRepository(tablet.db).find(_day);
    expect(day!.toJson(), _signals().toJson());
    final checkIn = await CheckInRepository(tablet.db).forDay(_day);
    expect(checkIn!.toJson(), _checkIn.toJson());
    expect(await tablet.store.outbox(), isEmpty);
    final row = await tablet.db.select(tablet.db.wellnessDays).getSingle();
    expect(row.updatedAt.isUtc || row.updatedAt.toUtc().year == 2026, isTrue);
  });

  test('Delete wellness data removes the days and check-ins in the '
      'account and on the other device', () async {
    await WellnessRepository(phone.db).put(_signals(), _t0);
    await CheckInRepository(phone.db).save(_checkIn);
    await phone.sync();
    await tablet.sync();

    await WellnessRepository(phone.db).deleteAll();
    await CheckInRepository(phone.db).deleteAll();
    await phone.sync();
    expect(server.live(SyncCollection.wellnessDays, '2026-12-13'), isNull);
    expect(server.live(SyncCollection.wellnessCheckIns, '2026-12-13'), isNull);

    await tablet.sync();
    expect(await WellnessRepository(tablet.db).all(), isEmpty);
    expect(await CheckInRepository(tablet.db).all(), isEmpty);
  });

  group('the score snapshot', () {
    SnapshotInputs inputs({double hrv = 42.5, bool withCheckIn = true}) =>
        snapshotLifter(
          days: [_signals(hrv: hrv)],
          checkIns: [if (withCheckIn) _checkIn],
          workouts: const [],
        );
    Future<Map<String, Object?>?> scoresOn(CalendarDay day) async =>
        (await WellnessRepository(phone.db).snapshots())[day]
            as Map<String, Object?>?;

    test('goes up with its day, is written once and survives a later read '
        'of the day', () async {
      final days = WellnessRepository(phone.db);
      await days.put(_signals(), _t0);
      final snapshots = WellnessSnapshots(days, clock: () => _t0);
      expect(await snapshots.refresh(inputs(), today: _day), 1);
      expect(await snapshots.refresh(inputs(), today: _day), 0);
      await phone.sync();
      final row = server.live(SyncCollection.wellnessDays, '2026-12-13');
      final scores = (row!['document']! as Map)[scoresKey] as Map;
      expect(scores['algorithm'], wellnessAlgorithm);
      expect(scores['readiness'], isA<int>());
      expect(scores[snapshotAtKey], '2026-12-13T08:00:00.000Z');

      await days.put(_signals(hrv: 47.5), _t0);
      expect((await scoresOn(_day))!['readiness'], scores['readiness']);
      expect(await snapshots.refresh(inputs(hrv: 47.5), today: _day), 1);
    });

    test('of a day the store said nothing of stands alone and makes no '
        'wellness day', () async {
      final days = WellnessRepository(phone.db);
      final snapshots = WellnessSnapshots(days, clock: () => _t0);
      final trained = snapshotLifter(
        days: const [],
        checkIns: const [],
        workouts: [
          for (final workout in snapshotWorkouts())
            if (workout.id == 'workout-2') workout,
        ],
      );
      // The day of the workout and the one after it.
      expect(await snapshots.refresh(trained, today: _day), 2);
      expect(await scoresOn(_day), isNotNull);
      expect(await days.all(), isEmpty);
      // A night read later joins the document.
      await days.put(_signals(), _t0);
      expect(await days.all(), hasLength(1));
      expect(await scoresOn(_day), isNotNull);
    });

    test('only from the day something changed on', () async {
      final days = WellnessRepository(phone.db);
      final snapshots = WellnessSnapshots(days, clock: () => _t0);
      final lifter = snapshotLifter();
      expect(
        await snapshots.refresh(
          lifter,
          today: snapshotDay,
          since: snapshotDay.addDays(-1),
        ),
        2,
      );
      // The first pass goes back to the first workout.
      expect(await snapshots.refresh(lifter, today: snapshotDay), 41);
    });

    test('from older formulas is redone however old its day, one from newer '
        'ones is not', () async {
      final days = WellnessRepository(phone.db);
      final old = snapshotDay.addDays(-300), newer = snapshotDay.addDays(-301);
      await days.writeSnapshot(old, {'algorithm': 2, 'sleep': 1}, _t0);
      await days.writeSnapshot(newer, {'algorithm': 99, 'sleep': 1}, _t0);
      await WellnessSnapshots(
        days,
        clock: () => _t0,
      ).refresh(snapshotLifter(), today: snapshotDay);
      expect((await scoresOn(old))!['algorithm'], wellnessAlgorithm);
      expect((await scoresOn(newer))!['algorithm'], 99);
    });
  });

  test('a backup restored on a second device merges with the account by '
      'day, without a second row', () async {
    await WellnessRepository(phone.db).put(_signals(), _t0);
    await CheckInRepository(phone.db).save(_checkIn);
    await phone.sync();

    await WellnessRepository(tablet.db)
        .restoreAll([_signals(hrv: 39.5)], DateTime.utc(2026, 12, 14));
    await CheckInRepository(tablet.db).restoreAll([_checkIn]);
    await tablet.sync();
    await phone.sync();

    for (final device in [phone, tablet]) {
      final rows = await device.db.select(device.db.wellnessDays).get();
      expect(rows.map((r) => r.id), ['2026-12-13']);
      expect((await WellnessRepository(device.db).find(_day))!.hrv, 39.5);
      expect(await CheckInRepository(device.db).all(), hasLength(1));
    }
  });
}
