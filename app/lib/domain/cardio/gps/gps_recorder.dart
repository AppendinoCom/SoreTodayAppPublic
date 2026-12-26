import 'dart:math' as math;

import 'elevation_gain.dart';
import 'gps_fix.dart';
import 'gps_profile.dart';
import 'gps_route.dart';
import 'position_smoother.dart';

/// Whether a recording counts what it receives.
enum GpsStatus {
  /// Not started yet.
  idle,
  recording,

  /// Paused by hand: nothing counts until resumed.
  paused,

  /// Paused by itself because the lifter stands still.
  autoPaused,
}

/// Turns the fixes of one outing into a route, a distance, a moving time
/// and a climb. Pure: no clock, no platform; every call carries its time.
///
/// * Bad fixes are dropped ([judgeFix]); three impossible jumps in a row
///   are believed instead (the lifter really is there, the old fix was
///   the bad one) and start a new section without adding distance.
/// * Positions are smoothed ([PositionSmoother]) and a point is added only
///   after [minStep] metres, so a receiver at rest adds nothing.
/// * After a lost signal ([gapAfter]) the straight line to the new fix is
///   counted when it is a plausible speed (a lower bound of what was
///   covered, nearer the truth than nothing) but not drawn: the route
///   gets a gap.
/// * Auto-pause stops the moving time when the lifter's speed over the
///   last seconds drops below the profile's stop speed, or when no fix
///   came for [staleAfter]; it backdates to the last movement.
class GpsRecorder {
  GpsRecorder(this.profile, {this.autoPause = false});

  final GpsProfile profile;
  bool autoPause;

  /// Metres a smoothed position must move to add a point.
  static const minStep = 3.0;

  /// Seconds without a fix that count as a lost signal.
  static const gapAfter = Duration(seconds: 10);

  /// Seconds without a fix after which auto-pause takes the lifter for
  /// standing still (a receiver set to report on movement goes quiet).
  static const staleAfter = Duration(seconds: 8);

  /// How far back the speed for auto-pause is measured.
  static const _stopWindow = Duration(seconds: 5);

  /// How far back the current speed shown is measured.
  static const _speedWindow = Duration(seconds: 15);

  GpsStatus _status = GpsStatus.idle;
  final _sections = <List<TrackPoint>>[[]];
  final _recent = <(DateTime, double, double)>[];
  PositionSmoother? _smoother;
  GpsFix? _lastKept;
  GpsFix? _lastSeen;
  int _tooFastInRow = 0;
  bool _restart = false;
  double _meters = 0;
  ElevationGain _climb = const ElevationGain();
  double _bankedSeconds = 0;
  DateTime? _activeSince;
  DateTime? _autoPausedAt;
  DateTime? _lastMoveAt;

  GpsStatus get status => _status;
  double get meters => _meters;

  /// Metres climbed.
  double get climb => _climb.gain;

  /// The last fix received, kept or not: what the signal looks like.
  GpsFix? get lastFix => _lastSeen;

  GpsRoute get route => GpsRoute([
    for (final section in _sections)
      if (section.isNotEmpty) List.unmodifiable(section),
  ]);

  /// Moving seconds by [now], pauses left out.
  double movingSeconds(DateTime now) {
    final since = _activeSince;
    if (since == null) return _bankedSeconds;
    return _bankedSeconds + math.max(0, _seconds(since, now));
  }

  /// Whether a usable fix came in the last [gapAfter].
  bool hasSignal(DateTime now) {
    final fix = _lastSeen;
    return fix != null &&
        fix.accuracy <= maxFixAccuracy &&
        now.difference(fix.time) <= gapAfter;
  }

  /// Metres a second over the last few seconds; `null` until known, 0
  /// while paused.
  double? currentSpeed() {
    if (_status != GpsStatus.recording) return 0;
    return _speedOver(_speedWindow);
  }

  /// Metres a second over the whole moving time; `null` before any.
  double? averageSpeed(DateTime now) {
    final seconds = movingSeconds(now);
    return seconds < 1 || _meters <= 0 ? null : _meters / seconds;
  }

  void start(DateTime now) {
    if (_status != GpsStatus.idle) return;
    _status = GpsStatus.recording;
    _activeSince = now;
  }

  void pause(DateTime now) {
    if (_status == GpsStatus.recording) _bank(now);
    if (_status == GpsStatus.recording || _status == GpsStatus.autoPaused) {
      _status = GpsStatus.paused;
      _activeSince = null;
      _restart = true;
    }
  }

  void resume(DateTime now) {
    if (_status != GpsStatus.paused) return;
    _status = GpsStatus.recording;
    _activeSince = now;
  }

  /// Auto-pause when no fix came for a while.
  void tick(DateTime now) {
    final last = _lastKept;
    if (!autoPause || _status != GpsStatus.recording || last == null) return;
    if (now.difference(last.time) > staleAfter) _autoPause();
  }

  void add(GpsFix fix) {
    _lastSeen = fix;
    if (_status == GpsStatus.idle || _status == GpsStatus.paused) return;
    final verdict = judgeFix(fix, _lastKept, profile);
    if (verdict == FixVerdict.tooFast && ++_tooFastInRow >= 3) {
      _restart = true;
    } else if (verdict != FixVerdict.keep) {
      return;
    }
    _tooFastInRow = 0;
    final last = _lastKept;
    if (last == null || _restart) return _begin(fix);
    _lastKept = fix;
    if (fix.time.difference(last.time) > gapAfter) return _afterGap(fix, last);
    _follow(fix);
  }

  void _follow(GpsFix fix) {
    final smoother = _smoother!.update(fix, fallbackSpeed: profile.manoeuvre);
    _smoother = smoother;
    _recent
      ..add((fix.time, smoother.latitude, smoother.longitude))
      ..removeWhere((r) => fix.time.difference(r.$1) > _speedWindow);
    _climb = _climb.add(fix.altitude, accuracy: fix.altitudeAccuracy);
    if (autoPause) _autoPauseBySpeed(fix.time);
    if (_status != GpsStatus.recording) return;
    final anchor = _sections.last.last;
    final step = metersBetween(
      anchor.latitude,
      anchor.longitude,
      smoother.latitude,
      smoother.longitude,
    );
    if (step < minStep) return;
    _meters += step;
    _lastMoveAt = fix.time;
    _addPoint(smoother.latitude, smoother.longitude, fix.time);
  }

  void _autoPauseBySpeed(DateTime at) {
    final speed = _speedOver(_stopWindow);
    if (speed == null) return;
    if (_status == GpsStatus.recording && speed < profile.stopSpeed) {
      _autoPause();
    } else if (_status == GpsStatus.autoPaused &&
        speed >= profile.resumeSpeed) {
      _status = GpsStatus.recording;
      _activeSince = at;
      _autoPausedAt = null;
    }
  }

  void _autoPause() {
    final since = _activeSince!;
    final moved = _lastMoveAt;
    final at = moved == null || moved.isBefore(since) ? since : moved;
    _bank(at);
    _status = GpsStatus.autoPaused;
    _activeSince = null;
    _autoPausedAt = at;
  }

  /// The first fix after a lost signal: a plausible move is counted in a
  /// straight line and the time is moving time; standing still, it is a
  /// pause like any other.
  void _afterGap(GpsFix fix, GpsFix last) {
    final anchor = _sections.last.last;
    final moved = metersBetween(
      anchor.latitude,
      anchor.longitude,
      fix.latitude,
      fix.longitude,
    );
    final seconds = _seconds(last.time, fix.time);
    if (moved / seconds < profile.stopSpeed) return _follow(fix);
    final pausedAt = _autoPausedAt;
    if (_status == GpsStatus.autoPaused && pausedAt != null) {
      _status = GpsStatus.recording;
      _activeSince = pausedAt;
      _autoPausedAt = null;
    }
    _meters += moved;
    _lastMoveAt = fix.time;
    _begin(fix);
  }

  void _begin(GpsFix fix) {
    _restart = false;
    _lastKept = fix;
    _smoother = PositionSmoother.start(fix);
    _recent
      ..clear()
      ..add((fix.time, fix.latitude, fix.longitude));
    _climb = ElevationGain(gain: _climb.gain)
        .add(fix.altitude, accuracy: fix.altitudeAccuracy);
    if (_sections.last.isNotEmpty) _sections.add([]);
    _lastMoveAt ??= fix.time;
    _addPoint(fix.latitude, fix.longitude, fix.time);
  }

  void _addPoint(double latitude, double longitude, DateTime at) =>
      _sections.last.add(
        TrackPoint(
          latitude: latitude,
          longitude: longitude,
          meters: _meters,
          seconds: movingSeconds(at),
          time: at,
          altitude: _climb.altitude,
        ),
      );

  void _bank(DateTime at) {
    final since = _activeSince;
    if (since != null) _bankedSeconds += math.max(0, _seconds(since, at));
  }

  double? _speedOver(Duration window) {
    if (_recent.length < 2) return null;
    final (now, lat, lon) = _recent.last;
    for (final (time, oldLat, oldLon) in _recent) {
      if (now.difference(time) > window) continue;
      final seconds = _seconds(time, now);
      if (seconds < window.inSeconds - 1) return null;
      return metersBetween(oldLat, oldLon, lat, lon) / seconds;
    }
    return null;
  }
}

double _seconds(DateTime from, DateTime to) =>
    to.difference(from).inMilliseconds / 1000;
