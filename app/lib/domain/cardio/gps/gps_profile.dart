import '../cardio_modality.dart';
import 'gps_fix.dart';

/// How GPS is read for one kind of outing: what speed is impossible, how
/// fast the lifter can change course, and what counts as standing still.
class GpsProfile {
  const GpsProfile({
    required this.maxSpeed,
    required this.stopSpeed,
    required this.resumeSpeed,
    required this.manoeuvre,
  });

  /// The profile of [modality]: a runner tops out near 12 m/s (a sprint
  /// world record), a walker or hiker near 4 m/s (a jog), a rider downhill
  /// near 25 m/s (90 km/h). Faster than that is a bad fix, not the lifter.
  factory GpsProfile.of(CardioModality modality) => switch (modality) {
    CardioModality.outdoorCycle => const GpsProfile(
      maxSpeed: 25,
      stopSpeed: 1,
      resumeSpeed: 2,
      manoeuvre: 4,
    ),
    CardioModality.walk || CardioModality.hike => const GpsProfile(
      maxSpeed: 4,
      stopSpeed: 0.3,
      resumeSpeed: 0.6,
      manoeuvre: 1.5,
    ),
    _ => const GpsProfile(
      maxSpeed: 12,
      stopSpeed: 0.4,
      resumeSpeed: 0.9,
      manoeuvre: 2.5,
    ),
  };

  /// Metres a second no one doing this reaches.
  final double maxSpeed;

  /// Below this the lifter is standing (auto-pause).
  final double stopSpeed;

  /// Above this a paused lifter is moving again; higher than [stopSpeed]
  /// so the pause does not flicker at a crawl.
  final double resumeSpeed;

  /// Metres a second the course can change by in a second: the smoother's
  /// process noise when the receiver gives no speed of its own.
  final double manoeuvre;
}

/// What becomes of a fix.
enum FixVerdict {
  keep,

  /// Its circle of error is too wide to draw a route from.
  inaccurate,

  /// Getting there from the last fix would need an impossible speed.
  tooFast,

  /// Not after the last fix (a repeat or a late one).
  outOfOrder,
}

/// The widest error circle a fix may have to count: 25 m keeps the fixes
/// of a street between houses and drops the cell-tower guesses of the
/// first seconds and of indoors.
const maxFixAccuracy = 25.0;

/// Whether [fix] counts, judged against the [last] one kept. The jump
/// allowed grows with both fixes' error circles, so two honest but rough
/// fixes are not taken for a teleport.
FixVerdict judgeFix(GpsFix fix, GpsFix? last, GpsProfile profile) {
  if (fix.accuracy <= 0 || fix.accuracy > maxFixAccuracy) {
    return FixVerdict.inaccurate;
  }
  if (last == null) return FixVerdict.keep;
  final seconds = fix.time.difference(last.time).inMilliseconds / 1000;
  if (seconds <= 0) return FixVerdict.outOfOrder;
  final moved = metersBetween(
    last.latitude,
    last.longitude,
    fix.latitude,
    fix.longitude,
  );
  final slack = fix.accuracy + last.accuracy;
  return moved - slack > profile.maxSpeed * seconds
      ? FixVerdict.tooFast
      : FixVerdict.keep;
}
