import 'dart:math' as math;

/// The launch animation's script: the kettlebell drops onto the centre,
/// lands with a squash, sparks fly and the flame catches, burns warm and
/// cools into the mark. Pure maths of elapsed time, so it is testable.
abstract final class LaunchTimes {
  static const impact = Duration(milliseconds: 520);
  static const flameStart = Duration(milliseconds: 600);
  static const flameFull = Duration(milliseconds: 1250);
  static const settled = Duration(milliseconds: 1600);
  static const fadeStart = Duration(milliseconds: 1800);
  static const total = Duration(milliseconds: 2100);
}

/// What the painter draws at one moment.
class LaunchFrame {
  const LaunchFrame({
    required this.drop,
    required this.tilt,
    required this.squash,
    required this.flameRise,
    required this.flicker,
    required this.flickerPhase,
    required this.heat,
    required this.sparks,
    required this.opacity,
  });

  /// The resting mark, as on the app icon.
  static const rest = LaunchFrame(
    drop: 0,
    tilt: 0,
    squash: 0,
    flameRise: 1,
    flicker: 0,
    flickerPhase: 0,
    heat: 0,
    sparks: null,
    opacity: 1,
  );

  /// Share of the fall still ahead: 1 off screen above, 0 at rest.
  final double drop;

  /// The kettlebell's swing while falling, radians.
  final double tilt;

  /// Landing squash: positive is flatter and wider, 0 is the true shape.
  final double squash;

  /// How far the flame has grown, 0 none to 1 full; may overshoot a little.
  final double flameRise;

  /// Strength of the flame's flicker, 0 still to 1 wild.
  final double flicker;

  /// Phase of the flicker waves, radians.
  final double flickerPhase;

  /// How warm the flame burns, 1 fire orange to 0 the brand green.
  final double heat;

  /// Progress of the landing sparks, 0 to 1; null when there are none.
  final double? sparks;

  /// Opacity of the whole launch screen.
  final double opacity;
}

/// The frame at [elapsed] since the animation started.
LaunchFrame launchFrameAt(Duration elapsed) {
  final ms = elapsed.inMicroseconds / 1000;
  final fall = _progress(ms, Duration.zero, LaunchTimes.impact);
  final sinceImpact = ms - _ms(LaunchTimes.impact);
  final rise = _progress(ms, LaunchTimes.flameStart, LaunchTimes.flameFull);
  final calm = _progress(ms, LaunchTimes.flameFull, LaunchTimes.settled);
  final spark = sinceImpact < 0 ? null : sinceImpact / 600;
  return LaunchFrame(
    // Gravity: slow at the top, fastest at the floor.
    drop: 1 - fall * fall,
    tilt: -0.22 * (1 - fall) * math.cos(fall * math.pi * 1.5),
    squash: sinceImpact < 0 ? 0 : _bounce(sinceImpact),
    flameRise: rise == 0 ? 0 : _easeOutBack(rise),
    flicker: rise == 0 ? 0 : (1 - _easeInOut(calm)) * math.min(1, rise * 2),
    flickerPhase: ms / 1000 * 2 * math.pi * 2.6,
    heat:
        1 -
        _easeInOut(_progress(ms, LaunchTimes.flameStart, LaunchTimes.settled)),
    sparks: spark == null || spark >= 1 ? null : spark,
    opacity:
        1 - _easeInOut(_progress(ms, LaunchTimes.fadeStart, LaunchTimes.total)),
  );
}

double _ms(Duration d) => d.inMicroseconds / 1000;

double _progress(double ms, Duration from, Duration to) =>
    ((ms - _ms(from)) / (_ms(to) - _ms(from))).clamp(0.0, 1.0);

/// A damped spring after the landing, settled within about 350 ms.
double _bounce(double msSinceImpact) {
  final t = msSinceImpact / 1000;
  if (t > 0.5) return 0;
  return 0.18 * math.exp(-t * 11) * math.cos(t * 2 * math.pi * 4.2);
}

double _easeInOut(double t) => t * t * (3 - 2 * t);

double _easeOutBack(double t) {
  const c1 = 1.4;
  const c3 = c1 + 1;
  final u = t - 1;
  return 1 + c3 * u * u * u + c1 * u * u;
}
