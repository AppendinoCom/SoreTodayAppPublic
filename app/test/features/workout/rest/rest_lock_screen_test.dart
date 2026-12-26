import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/live_activity/live_activity_channel.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/domain/live_activity/lock_screen_rest.dart';
import 'package:soretoday/domain/rest/rest_rules.dart';
import 'package:soretoday/domain/rest/rest_timer.dart';
import 'package:soretoday/features/workout/rest/rest_lock_screen.dart';
import 'package:soretoday/features/workout/rest/rest_signals.dart';
import 'package:soretoday/features/workout/rest/rest_timer_controller.dart';

import '../../../support/test_database.dart';
import '../workout_harness.dart';

/// Records the rests the phone would put on the lock screen.
class _FakeChannel extends LiveActivityChannel {
  _FakeChannel() : super(isSupported: false);

  final sent = <LockScreenRest?>[];

  @override
  Future<void> sendRest(LockScreenRest? rest) async => sent.add(rest);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeChannel channel;
  late ProviderContainer container;
  final t0 = DateTime.utc(2026, 12, 9, 10);
  var now = t0;

  setUp(() {
    now = t0;
    channel = _FakeChannel();
    final db = testDatabase();
    addTearDown(db.close);
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => now),
        restSignalsProvider.overrideWithValue(FakeRestSignals()),
        liveActivityChannelProvider.overrideWithValue(channel),
      ],
    );
    addTearDown(container.dispose);
    keepRestOnLockScreen(container);
  });

  RestTimerController timer() => container.read(restTimerProvider.notifier);
  LockScreenRest rest(int seconds) => LockScreenRest(
    workoutId: 'w1',
    endsAt: t0.add(Duration(seconds: seconds)),
  );

  test('a rest started, changed and skipped reaches the lock screen', () {
    timer().start(const RestPlan(90, RestKind.set), workoutId: 'w1');
    timer().shift(15);
    timer().shift(-30);
    timer().skip();
    expect(channel.sent, [rest(90), rest(105), rest(75), null]);
  });

  test('the next set\'s rest replaces the one running', () {
    timer().start(const RestPlan(90, RestKind.set), workoutId: 'w1');
    now = t0.add(const Duration(seconds: 40));
    timer().start(const RestPlan(90, RestKind.set), workoutId: 'w1');
    expect(channel.sent, [rest(90), rest(130)]);
  });

  test('only a change goes out: a card shrunk to a circle sends nothing', () {
    timer().start(const RestPlan(90, RestKind.set), workoutId: 'w1');
    timer().show(RestDisplay.mini);
    expect(channel.sent, [rest(90)]);
  });

  test('a rest started with the Rest button in a workout reaches it too', () {
    timer().start(const RestPlan(150, RestKind.manual), workoutId: 'w1');
    timer().shift(15);
    timer().skip();
    expect(channel.sent, [rest(150), rest(165), null]);
  });

  test('a rest started outside a workout stays off the lock screen', () {
    timer().start(const RestPlan(90, RestKind.manual));
    expect(channel.sent, isEmpty);
  });
}
