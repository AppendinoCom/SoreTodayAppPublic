import '../cardio/heart_zones.dart';

/// Heart rate over a stretch of time (a cardio segment timed on the
/// phone): time-weighted average, highest, and seconds in each zone.
class HeartTally {
  HeartTally({this.zones});

  /// The lifter's zones; without them no zone time is counted.
  HeartZones? zones;

  int? _lastBpm;
  DateTime? _lastAt;
  var _weighted = 0.0;
  var _seconds = 0.0;
  int? _max;

  /// Counts the stretches begun, so that an old Undo leaves a new one be.
  var _stretch = 0;
  final _zoneSeconds = <double>[0, 0, 0, 0, 0];

  /// Gaps longer than this (strap off) are not counted.
  static const _longestGap = Duration(seconds: 10);

  void add(int bpm, DateTime at) {
    final lastBpm = _lastBpm;
    final lastAt = _lastAt;
    if (lastBpm != null && lastAt != null) {
      final gap = at.difference(lastAt);
      if (!gap.isNegative && gap <= _longestGap) {
        final seconds = gap.inMilliseconds / 1000;
        _weighted += lastBpm * seconds;
        _seconds += seconds;
        final zone = zones?.zoneOf(lastBpm);
        if (zone != null) _zoneSeconds[zone - 1] += seconds;
      }
    }
    _lastBpm = bpm;
    _lastAt = at;
    _max = _max == null || bpm > _max! ? bpm : _max;
  }

  /// What the stretch came to, `null` without a counted second; starts a
  /// new stretch either way.
  ({int average, int max, List<int>? zoneSeconds})? take() {
    final result = _seconds <= 0
        ? null
        : (
            average: (_weighted / _seconds).round(),
            max: _max!,
            zoneSeconds: zones == null
                ? null
                : [for (final s in _zoneSeconds) s.round()],
          );
    _stretch++;
    _weighted = 0;
    _seconds = 0;
    _max = _lastBpm;
    for (var i = 0; i < 5; i++) {
      _zoneSeconds[i] = 0;
    }
    return result;
  }

  /// Starts the stretch over (its segment was); gives back what counts the
  /// readings before in again, while the same stretch still runs.
  void Function() restart() {
    final (weighted, seconds, max) = (_weighted, _seconds, _max);
    final zoneSeconds = [..._zoneSeconds];
    take();
    final stretch = _stretch;
    return () {
      if (_stretch != stretch) return;
      _weighted += weighted;
      _seconds += seconds;
      for (var i = 0; i < 5; i++) {
        _zoneSeconds[i] += zoneSeconds[i];
      }
      if (max != null && (_max == null || max > _max!)) _max = max;
    };
  }
}
