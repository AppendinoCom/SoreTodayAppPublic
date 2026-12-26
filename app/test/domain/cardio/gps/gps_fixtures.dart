import 'dart:math' as math;

import 'package:soretoday/domain/cardio/gps/gps_fix.dart';

/// Synthetic GPS for tests: a made-up spot in open country, no real
/// person's route. Noise is seeded, so every run is the same.
const originLat = 47.5;
const originLon = 19.0;

final t0 = DateTime.utc(2026, 12, 8, 7);

const _metersPerDegreeLat = 111195.0;
double _metersPerDegreeLon(double lat) =>
    _metersPerDegreeLat * math.cos(lat * math.pi / 180);

/// Builds fixes leg by leg: walk [meters] at [speed] towards [bearing]
/// degrees (0 north, 90 east), one fix every [every] seconds, each off by
/// up to [noise] metres in a random direction.
class FixTrail {
  FixTrail({int seed = 1, this.noise = 3, this.accuracy = 6})
    : _random = math.Random(seed);

  final math.Random _random;
  final double noise;
  final double accuracy;
  final fixes = <GpsFix>[];

  double _north = 0;
  double _east = 0;
  double altitude = 120;
  DateTime time = t0;

  /// Moves [meters] at [speed], climbing [climb] metres on the way.
  void leg(
    double meters, {
    double speed = 3,
    double bearing = 0,
    double every = 1,
    double climb = 0,
    double altitudeNoise = 0,
  }) {
    final steps = (meters / (speed * every)).round();
    final rad = bearing * math.pi / 180;
    for (var i = 0; i < steps; i++) {
      _north += math.cos(rad) * speed * every;
      _east += math.sin(rad) * speed * every;
      altitude += climb / steps;
      _advance(every);
      _emit(speed, altitudeNoise);
    }
  }

  /// Stands still for [seconds], a fix every [every] seconds.
  void stand(double seconds, {double every = 1}) {
    for (var t = 0.0; t < seconds; t += every) {
      _advance(every);
      _emit(0, 0);
    }
  }

  /// No fixes for [seconds] while moving [meters] towards [bearing].
  void lose(double seconds, {double meters = 0, double bearing = 0}) {
    final rad = bearing * math.pi / 180;
    _north += math.cos(rad) * meters;
    _east += math.sin(rad) * meters;
    _advance(seconds);
  }

  /// One fix [meters] off the true spot, as a reflection off a wall gives.
  void spike(double meters) {
    _advance(1);
    fixes.add(_fix(_north + meters, _east, 0, 0));
  }

  void _advance(double seconds) =>
      time = time.add(Duration(milliseconds: (seconds * 1000).round()));

  void _emit(double speed, double altitudeNoise) {
    final angle = _random.nextDouble() * 2 * math.pi;
    final off = _random.nextDouble() * noise;
    final up = (_random.nextDouble() * 2 - 1) * altitudeNoise;
    fixes.add(
      _fix(
        _north + math.cos(angle) * off,
        _east + math.sin(angle) * off,
        speed,
        up,
      ),
    );
  }

  GpsFix _fix(double north, double east, double speed, double up) {
    final lat = originLat + north / _metersPerDegreeLat;
    return GpsFix(
      latitude: lat,
      longitude: originLon + east / _metersPerDegreeLon(lat),
      time: time,
      accuracy: accuracy,
      altitude: altitude + up,
      altitudeAccuracy: 5,
      speed: speed,
    );
  }
}
