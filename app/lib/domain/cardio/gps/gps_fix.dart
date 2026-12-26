import 'dart:math' as math;

/// One reading of the phone's location, as the platform gives it.
class GpsFix {
  const GpsFix({
    required this.latitude,
    required this.longitude,
    required this.time,
    required this.accuracy,
    this.altitude,
    this.altitudeAccuracy,
    this.speed,
  });

  /// Degrees, WGS 84.
  final double latitude;
  final double longitude;
  final DateTime time;

  /// Horizontal accuracy in metres (the radius the true spot is likely in).
  final double accuracy;

  /// Metres above sea level; `null` when the fix has none.
  final double? altitude;

  /// Vertical accuracy in metres; `null` or 0 when unknown.
  final double? altitudeAccuracy;

  /// The speed the receiver measured (Doppler), metres a second; `null`
  /// or negative when it has none.
  final double? speed;
}

const _earthRadius = 6371008.8;

double _radians(double degrees) => degrees * math.pi / 180;

/// The distance in metres between two spots along the earth's surface
/// (haversine: exact enough for the few metres between two fixes and the
/// kilometres of a whole route).
double metersBetween(double lat1, double lon1, double lat2, double lon2) {
  final dLat = _radians(lat2 - lat1);
  final dLon = _radians(lon2 - lon1);
  final a =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(_radians(lat1)) *
          math.cos(_radians(lat2)) *
          math.pow(math.sin(dLon / 2), 2);
  return 2 * _earthRadius * math.asin(math.min(1, math.sqrt(a)));
}
