import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/watch/watch_heart.dart';
import 'package:soretoday/domain/watch/watch_live.dart';

void main() {
  final t0 = DateTime.utc(2026, 12, 16, 9, 28);

  test('reads the watch heart message and drops anything else', () {
    final heart = WatchHeart.fromJson({
      'workoutId': 'w1',
      'at': '2026-12-16T09:28:00.000Z',
      'hr': 104,
    });
    expect(heart?.bpm, 104);
    expect(heart?.at, t0);
    expect(
      WatchHeart.fromJson({'workoutId': 'w1', 'at': 'x', 'hr': 1}),
      isNull,
    );
    expect(WatchHeart.fromJson({'workoutId': 'w1', 'at': '$t0'}), isNull);
  });

  test('the watch reading of this workout: its own sensor during lifting, '
      'the newer one during cardio', () {
    final own = WatchHeart(workoutId: 'w1', bpm: 104, at: t0);
    expect(watchHeartReading(workoutId: 'w1', own: own), (
      bpm: 104,
      source: 'Apple Watch',
      at: t0,
    ));
    expect(watchHeartReading(workoutId: 'other', own: own), isNull);

    final live = WatchLive(
      workoutId: 'w1',
      at: t0.add(const Duration(seconds: 1)),
      heartRate: 140,
      source: 'Polar H10',
    );
    expect(watchHeartReading(workoutId: 'w1', own: own, live: live)?.bpm, 140);
    expect(
      watchHeartReading(
        workoutId: 'w1',
        own: WatchHeart(
          workoutId: 'w1',
          bpm: 150,
          at: t0.add(const Duration(seconds: 2)),
        ),
        live: live,
      )?.bpm,
      150,
    );
    expect(watchHeartReading(workoutId: 'w1', live: live)?.source, 'Polar H10');
  });
}
