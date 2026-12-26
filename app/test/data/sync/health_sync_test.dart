import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/gym_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/wellness/check_in_repository.dart';
import 'package:soretoday/data/wellness/wellness_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/sync/sync_collection.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/readiness.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';
import 'package:soretoday/domain/wellness/workout_readiness.dart';

import '../../support/fake_sync_server.dart';
import '../../support/sync_devices.dart';

// Made-up values only: no real lifter's health data in tests.
final _day = CalendarDay(2026, 12, 13);
final _t0 = DateTime.utc(2026, 12, 13, 8);
const _answer = 'readinessPlan.2026-12-13';

/// Health data goes to the account only when the lifter turned *Sync
/// health data* on (docs/WELLNESS.md 1.7).
void main() {
  late FakeSyncServer server;
  late TestDevice phone;

  setUp(() async {
    server = FakeSyncServer(now: () => DateTime.utc(2030));
    phone = TestDevice(server);
    await WellnessRepository(phone.db)
        .put(WellnessDay(day: _day, nightHr: 53), _t0);
    await CheckInRepository(phone.db).save(
      CheckIn(day: _day, soreness: 2, rested: 4, stress: 1, answeredAt: _t0),
    );
    await SettingsRepository(phone.db)
        .put(_answer, {'choice': 'hold', 'score': 41});
    await GymRepository(phone.db).save(const Gym(id: 'g', name: 'Home'));
  });
  tearDown(() => phone.close());

  bool hasHealthData() =>
      server.has(SyncCollection.wellnessDays, '2026-12-13') ||
      server.has(SyncCollection.wellnessCheckIns, '2026-12-13') ||
      server.has(SyncCollection.settings, _answer);

  for (final (name, health) in [('not answered', null), ('off', false)]) {
    test('$name: training goes up, health data waits here', () async {
      await phone.signIn(health: health);
      await phone.sync();
      expect(server.live(SyncCollection.gyms, 'g')?['name'], 'Home');
      expect(hasHealthData(), isFalse);
      // Nothing to send, so no edit starts a sync for it.
      expect(await phone.store.hasChanges(health: false), isFalse);
      expect(await phone.store.hasChanges(health: true), isTrue);
    });
  }

  test('turning it on sends what waited; turning it off stops the '
      'rest', () async {
    await phone.signIn(health: false);
    await phone.sync();
    await phone.account.setSendsHealth(sends: true);
    await phone.sync();
    expect(server.live(SyncCollection.wellnessDays, '2026-12-13'), isNotNull);
    expect(
      server.live(SyncCollection.wellnessCheckIns, '2026-12-13'),
      isNotNull,
    );
    expect(server.live(SyncCollection.settings, _answer), isNotNull);

    await phone.account.setSendsHealth(sends: false);
    final next = CalendarDay(2026, 12, 14);
    await WellnessRepository(phone.db)
        .put(WellnessDay(day: next, nightHr: 55), _t0);
    await phone.sync();
    expect(server.has(SyncCollection.wellnessDays, '2026-12-14'), isFalse);
    expect(server.live(SyncCollection.wellnessDays, '2026-12-13'), isNotNull);
  });

  test('a deletion goes up even when it is off', () async {
    await phone.signIn();
    await phone.sync();
    await phone.account.setSendsHealth(sends: false);
    await phone.db.delete(phone.db.wellnessDays).go();
    expect(await phone.store.hasChanges(health: false), isTrue);
    await phone.sync();
    expect(server.live(SyncCollection.wellnessDays, '2026-12-13'), isNull);
  });

  test('health data of another device still comes down', () async {
    final tablet = TestDevice(server);
    addTearDown(tablet.close);
    await phone.signIn();
    await phone.sync();
    await tablet.signIn(health: false);
    await tablet.sync();
    final day = await WellnessRepository(tablet.db).find(_day);
    expect(day?.nightHr, 53);
  });

  test('a workout goes up without the band and score of its Readiness '
      'mark, and keeps them here', () async {
    await phone.signIn(health: false);
    final workouts = WorkoutRepository(phone.db);
    final workout = await workouts.start(at: _t0, name: 'Push');
    const mark = WorkoutReadiness(
      level: ReadinessEase.lighter,
      band: ReadinessBand.low,
      score: 28,
      patched: ['d1.press'],
    );
    await workouts.setReadiness(workout.id, mark);
    await phone.sync();
    final sent = server.live(SyncCollection.workouts, workout.id)!;
    expect(sent['readiness'], {
      'level': 'lighter',
      'patched': ['d1.press'],
    });

    // The server's own copy comes down again and changes nothing here.
    await phone.db.customUpdate('UPDATE sync_accounts SET cursor = 0');
    await phone.sync();
    final here = await workouts.find(workout.id);
    expect(here!.readiness!.toJson(), mark.toJson());
  });

  test('another account is asked again', () async {
    await phone.signIn();
    expect(await phone.account.sendsHealth(), isTrue);
    await phone.account.replaceWith('someone-else');
    expect(await phone.account.sendsHealth(), isNull);
  });
}
