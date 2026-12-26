/// The weights and thresholds of Sleep (docs/WELLNESS.md part 2). Starting
/// values to tune on real data; every sleep rule reads them from here.
abstract final class SleepRules {
  // The Sleep score of a measured night (§2.1). Weights in percent.

  static const timeAsleepWeight = 30.0;
  static const efficiencyWeight = 15.0;
  static const continuityWeight = 10.0;
  static const deepWeight = 12.5;
  static const remWeight = 12.5;
  static const heartRateDipWeight = 10.0;
  static const bedtimeWeight = 10.0;

  /// Time asleep as a share of sleep needed: 0 points at the first, 100 at
  /// the second.
  static const timeAsleepZero = 0.5;
  static const timeAsleepFull = 1.0;

  /// Asleep as a share of in bed.
  static const efficiencyZero = 0.75;
  static const efficiencyFull = 0.95;

  /// Awakenings that cost nothing, the points each further one costs and
  /// the fewest points continuity can fall to.
  static const freeAwakenings = 1;
  static const pointsPerAwakening = 15.0;
  static const continuityFloor = 10.0;

  /// The deep target as a share of sleep needed: [deepShareYoung] up to
  /// [deepYoungAge], [deepShareOld] from [deepOldAge], linear between;
  /// [deepShareUnknownAge] when the age is not known.
  static const deepShareYoung = 0.16;
  static const deepShareOld = 0.10;
  static const deepYoungAge = 30;
  static const deepOldAge = 70;
  static const deepShareUnknownAge = 0.13;

  /// REM sleep for 100 points, as a share of sleep needed.
  static const remShare = 0.20;

  /// Heart rate dip, (day − night) / day: 0 points at the first, 100 at the
  /// second.
  static const dipZero = 0.05;
  static const dipFull = 0.15;

  /// Minutes from the usual bedtime that cost every point.
  static const bedtimeZeroMinutes = 120;

  /// The usual bedtime is the circular mean of the first asleep moments of
  /// the last [bedtimeWindowNights] nights, and needs at least
  /// [bedtimeMinimumNights] of them.
  static const bedtimeWindowNights = 7;
  static const bedtimeMinimumNights = 3;

  /// Bands: this many points and more.
  static const greatFrom = 85;
  static const goodFrom = 70;
  static const fairFrom = 50;

  // A night logged in the check-in (§2.5).

  static const loggedTimeWeight = 0.55;
  static const loggedQualityWeight = 0.25;
  static const loggedBedtimeWeight = 0.20;

  /// The exponent on time asleep against sleep needed: a short night costs
  /// more than its share.
  static const loggedTimeExponent = 1.6;

  /// The bedtime part while there is no usual bedtime yet.
  static const loggedBedtimeUnknown = 0.8;

  /// A logged night is held within 0 … this many minutes.
  static const loggedLongestMinutes = 16 * 60;

  /// A logged score is held within these.
  static const loggedLowest = 1;
  static const loggedHighest = 100;

  // Sleep needed (§2.2).

  /// Extra minutes for each load point of the day, and their most.
  static const strainMinutesPerPoint = 0.25;
  static const strainMostMinutes = 45.0;

  /// The share of the sleep debt added to tonight, and its most.
  static const debtShare = 0.25;
  static const debtMostMinutes = 60.0;

  /// Sleep needed is at most the goal and this much more.
  static const neededMostOverGoal = 90.0;

  // Sleep bank (§2.3).

  /// The weights of the last nights, newest first.
  static const bankWeights = [1.0, 0.85, 0.7, 0.55, 0.4, 0.25, 0.1];
}
