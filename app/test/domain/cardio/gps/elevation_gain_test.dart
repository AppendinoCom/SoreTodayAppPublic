import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/gps/elevation_gain.dart';

ElevationGain _feed(Iterable<double> altitudes, {double? accuracy}) {
  var gain = const ElevationGain();
  for (final altitude in altitudes) {
    gain = gain.add(altitude, accuracy: accuracy);
  }
  return gain;
}

void main() {
  final random = math.Random(7);
  double noise(double size) => (random.nextDouble() * 2 - 1) * size;

  test('ten minutes of flat ground with wandering altitudes climbs next to nothing', () {
    final gain = _feed([for (var i = 0; i < 600; i++) 200 + noise(3)]);
    expect(gain.gain, lessThan(5));
  });

  test('a steady climb counts once', () {
    final gain = _feed([for (var i = 0; i <= 500; i++) 200 + i * 0.1]);
    expect(gain.gain, closeTo(50, 4));
  });

  test('up, down and up again counts both climbs', () {
    final gain = _feed([
      for (var i = 0; i <= 300; i++) 100 + i * 0.1,
      for (var i = 0; i <= 300; i++) 130 - i * 0.1,
      for (var i = 0; i <= 200; i++) 100 + i * 0.1 + noise(2),
    ]);
    expect(gain.gain, closeTo(50, 6));
  });

  test('ignores altitudes with poor vertical accuracy', () {
    final gain = _feed([100, 150, 200], accuracy: 30);
    expect(gain.gain, 0);
    expect(gain.altitude, isNull);
  });
}
