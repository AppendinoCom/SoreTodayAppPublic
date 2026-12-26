import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/heart_zones.dart';
import 'package:soretoday/domain/heart_rate/workout_heart_rate.dart';

void main() {
  final start = DateTime(2026, 12, 8, 7);
  final end = start.add(const Duration(minutes: 10));
  final zones = HeartZones(const [120, 140, 160, 180]);

  HeartRateSample at(int seconds, double bpm) =>
      HeartRateSample(start.add(Duration(seconds: seconds)), bpm);

  test('each reading counts until the next, the time going to its zone', () {
    final rate = workoutHeartRateOf(
      [at(0, 130), at(30, 150), at(60, 170)],
      start: start,
      end: start.add(const Duration(seconds: 90)),
      zones: zones,
    )!;
    expect(rate.average, 150);
    expect(rate.max, 170);
    expect(rate.zoneSeconds, [0, 30, 30, 30, 0]);
  });

  test('a gap in the readings counts a minute at most', () {
    final rate = workoutHeartRateOf(
      [at(0, 100), at(500, 170)],
      start: start,
      end: end,
      zones: zones,
    )!;
    expect(rate.zoneSeconds, [maxReadingSeconds, 0, 0, maxReadingSeconds, 0]);
  });

  test('readings outside the workout are left out; none gives nothing', () {
    expect(
      workoutHeartRateOf([at(-60, 150), at(700, 150)], start: start, end: end),
      isNull,
    );
    final rate = workoutHeartRateOf([at(10, 140)], start: start, end: end)!;
    expect(rate.average, 140);
    expect(rate.zoneSeconds, isNull);
  });
}
