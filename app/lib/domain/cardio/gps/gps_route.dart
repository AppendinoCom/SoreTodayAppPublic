/// One point of a recorded route: where (smoothed), and how far and how
/// long into the moving part of the session it was reached.
class TrackPoint {
  const TrackPoint({
    required this.latitude,
    required this.longitude,
    required this.meters,
    required this.seconds,
    required this.time,
    this.altitude,
  });

  final double latitude;
  final double longitude;

  /// Metres covered since the start, at this point.
  final double meters;

  /// Moving seconds since the start (pauses left out), at this point.
  final double seconds;

  /// When the fix of this point was taken.
  final DateTime time;

  /// Eased altitude, metres; `null` without one.
  final double? altitude;
}

/// A recorded route: its points in sections. A new section starts after
/// a lost signal or a pause by hand, so the drawing leaves a gap there
/// instead of a straight line through the houses; [TrackPoint.meters] and
/// [TrackPoint.seconds] run on across sections.
class GpsRoute {
  const GpsRoute(this.sections);

  final List<List<TrackPoint>> sections;

  static const empty = GpsRoute([]);

  Iterable<TrackPoint> get points => sections.expand((s) => s);

  bool get isEmpty => points.isEmpty;

  /// Metres covered at the end.
  double get meters => isEmpty ? 0 : points.last.meters;
}

/// A split of [meters] (a kilometre or a mile, or what is left at the end)
/// and the moving [seconds] it took.
class RouteSplit {
  const RouteSplit({required this.meters, required this.seconds});

  final double meters;
  final int seconds;

  /// Seconds per [unitMeters] over this split.
  double paceOver(double unitMeters) => seconds / meters * unitMeters;
}

/// The splits of [route] every [unitMeters], the last one partial when at
/// least a tenth of a unit is left. The time at each mark is read between
/// the two points around it.
List<RouteSplit> routeSplits(GpsRoute route, double unitMeters) {
  final points = route.points.toList();
  if (points.length < 2 || unitMeters <= 0) return const [];
  final splits = <RouteSplit>[];
  var mark = unitMeters;
  var lastSeconds = 0.0;
  for (var i = 1; i < points.length; i++) {
    final a = points[i - 1];
    final b = points[i];
    while (b.meters >= mark && b.meters > a.meters) {
      final share = (mark - a.meters) / (b.meters - a.meters);
      final at = a.seconds + share * (b.seconds - a.seconds);
      splits.add(
        RouteSplit(meters: unitMeters, seconds: (at - lastSeconds).round()),
      );
      lastSeconds = at;
      mark += unitMeters;
    }
  }
  final rest = points.last.meters - (mark - unitMeters);
  if (rest >= unitMeters / 10) {
    splits.add(
      RouteSplit(
        meters: rest,
        seconds: (points.last.seconds - lastSeconds).round(),
      ),
    );
  }
  return splits;
}

/// Metres climbed over [route]'s points with eased altitudes, counting
/// only rises past [threshold] (the recorder's own count is what the set
/// gets; this is for a route read back).
double routeClimb(GpsRoute route, {double threshold = 3}) {
  double? reference;
  var gain = 0.0;
  for (final point in route.points) {
    final altitude = point.altitude;
    if (altitude == null) continue;
    reference ??= altitude;
    if (altitude >= reference + threshold) {
      gain += altitude - reference;
      reference = altitude;
    } else if (altitude <= reference - threshold) {
      reference = altitude;
    }
  }
  return gain;
}
