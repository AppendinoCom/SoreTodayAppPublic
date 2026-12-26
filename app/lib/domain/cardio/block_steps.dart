/// The shortest and longest time of one part, in seconds.
const minPartSeconds = 5;
const maxPartSeconds = 4 * 3600;

/// The step a time of [seconds] moves by, [up] or down: 5 s under a
/// minute, 15 s under 5 minutes, then a minute. Going down a step lands
/// on the boundary first (1:00 → 0:55, 5:00 → 4:45).
int durationStep(int seconds, {required bool up}) {
  final at = up ? seconds : seconds - 1;
  if (at < 60) return 5;
  if (at < 300) return 15;
  return 60;
}

/// [seconds] one step [up] or down, on the step's grid, within the limits.
int stepDuration(int seconds, {required bool up}) {
  final step = durationStep(seconds, up: up);
  final next = up
      ? (seconds ~/ step + 1) * step
      : ((seconds + step - 1) ~/ step - 1) * step;
  return next.clamp(minPartSeconds, maxPartSeconds);
}

/// The shortest and longest distance of one part, in the lifter's unit
/// (km or mi).
const minPartDistance = 0.1;
const maxPartDistance = 100.0;

/// [value] in km or mi one step [up] or down: 0.1 under 1, 0.25 under 5,
/// then 0.5; on the step's grid, within the limits.
double stepDistance(double value, {required bool up}) {
  final at = up ? value : value - 0.001;
  final step = at < 1
      ? 0.1
      : at < 5
      ? 0.25
      : 0.5;
  final units = value / step;
  final next = up ? (units + 0.001).floor() + 1 : (units - 0.001).ceil() - 1;
  final stepped = (next * step * 100).round() / 100;
  return stepped.clamp(minPartDistance, maxPartDistance);
}

/// The rounds of an interval set one [up] or down.
int stepRounds(int rounds, {required bool up, int min = 2, int max = 50}) =>
    (up ? rounds + 1 : rounds - 1).clamp(min, max);
