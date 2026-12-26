import 'dart:math' as math;

import 'gps_fix.dart';

/// A one-state Kalman filter over latitude and longitude: each fix pulls
/// the estimate towards itself by how sure it is (its accuracy) against
/// how far the lifter could have moved since (time × speed). Standing
/// still, the estimate barely shifts, so the jitter of a receiver at rest
/// adds no distance; running, it follows the fixes closely.
class PositionSmoother {
  const PositionSmoother._(
    this.latitude,
    this.longitude,
    this._variance,
    this._time,
  );

  /// Starts at [fix] as it is.
  factory PositionSmoother.start(GpsFix fix) => PositionSmoother._(
    fix.latitude,
    fix.longitude,
    fix.accuracy * fix.accuracy,
    fix.time,
  );

  final double latitude;
  final double longitude;

  /// Square metres of uncertainty of the estimate.
  final double _variance;
  final DateTime _time;

  /// The estimate after [fix]. The movement allowed per second is the
  /// receiver's own speed when it gives one (at least half a metre a
  /// second, it is noisy too), else [fallbackSpeed].
  PositionSmoother update(GpsFix fix, {required double fallbackSpeed}) {
    final seconds = fix.time.difference(_time).inMilliseconds / 1000;
    final measured = fix.speed;
    final speed = measured != null && measured >= 0
        ? math.max(0.5, measured)
        : fallbackSpeed;
    final predicted = _variance + math.max(0, seconds) * speed * speed;
    final noise = fix.accuracy * fix.accuracy;
    final gain = predicted / (predicted + noise);
    return PositionSmoother._(
      latitude + gain * (fix.latitude - latitude),
      longitude + gain * (fix.longitude - longitude),
      (1 - gain) * predicted,
      fix.time,
    );
  }
}
