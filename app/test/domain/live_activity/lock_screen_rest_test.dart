import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/live_activity/lock_screen_rest.dart';
import 'package:soretoday/domain/rest/rest_rules.dart';
import 'package:soretoday/domain/rest/rest_timer.dart';

final _t0 = DateTime.utc(2026, 12, 9, 10);

RestTimer _rest({String? workoutId = 'w1', int seconds = 90}) =>
    RestTimer.start(
      RestPlan(seconds, RestKind.set),
      now: _t0,
      workoutId: workoutId,
    );

void main() {
  test('a running rest of a workout is counted down to its end', () {
    final rest = lockScreenRestOf(_rest(), now: _t0.add(seconds(10)));
    expect(rest, LockScreenRest(workoutId: 'w1', endsAt: _t0.add(seconds(90))));
    expect(rest!.toJson(), {
      'workoutId': 'w1',
      'endsAt': _t0.add(seconds(90)).millisecondsSinceEpoch,
    });
  });

  test('no rest, an ended rest or one outside a workout shows none', () {
    expect(lockScreenRestOf(null, now: _t0), isNull);
    expect(lockScreenRestOf(_rest(), now: _t0.add(seconds(90))), isNull);
    expect(lockScreenRestOf(_rest(workoutId: null), now: _t0), isNull);
  });

  test('a rest made longer or shorter shows its new end', () {
    final longer = _rest().shifted(15, now: _t0);
    final shorter = _rest().shifted(-30, now: _t0);
    expect(lockScreenRestOf(longer, now: _t0)!.endsAt, _t0.add(seconds(105)));
    expect(lockScreenRestOf(shorter, now: _t0)!.endsAt, _t0.add(seconds(60)));
  });
}

Duration seconds(int value) => Duration(seconds: value);
