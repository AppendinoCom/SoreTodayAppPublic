import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/watch/watch_live.dart';

void main() {
  test('a live reading from the watch is read whole', () {
    final live = WatchLive.fromJson({
      'workoutId': 'w1',
      'at': '2026-12-08T19:16:20.000Z',
      'hr': 142,
      'zone': 3,
      'targetZone': 2,
      'source': 'Apple Watch',
      'segment': 2,
      'segments': 6,
      'title': 'Work',
      'left': 252,
      'meters': 1200.5,
      'pace': 312,
      'elapsed': 600,
      'paused': true,
      'estimate': true,
    })!;
    expect(live.heartRate, 142);
    expect(live.zone, 3);
    expect(live.targetZone, 2);
    expect(live.secondsLeft, 252);
    expect(live.meters, 1200.5);
    expect(live.isPaused, isTrue);
    expect(live.isEstimate, isTrue);
  });

  test('a reading without a workout is no reading', () {
    expect(WatchLive.fromJson({'at': '2026-12-08T19:16:20.000Z'}), isNull);
  });

  test('a reading older than 15 seconds is stale', () {
    final live = WatchLive.fromJson({
      'workoutId': 'w1',
      'at': '2026-12-08T19:16:20.000Z',
    })!;
    expect(live.isFreshAt(DateTime.utc(2026, 12, 8, 19, 16, 30)), isTrue);
    expect(live.isFreshAt(DateTime.utc(2026, 12, 8, 19, 16, 40)), isFalse);
  });
}
