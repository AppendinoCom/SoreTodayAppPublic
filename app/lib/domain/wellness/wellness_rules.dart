/// The thresholds of the wellness foundation (docs/WELLNESS.md §1.2–1.5).
/// Starting values to tune on real data; every rule reads them from here.
library;

// The night (§1.2).

/// Sleep samples of one source less than this far apart are one session.
const sleepSessionGap = Duration(minutes: 30);

/// A session is a main sleep with at least this much asleep.
const mainSleepMinimum = Duration(hours: 3);

/// A shorter session counts as a nap with at least this much asleep.
const napMinimum = Duration(minutes: 15);

/// An awake span inside the night of at least this long is an awakening.
const awakeningMinimum = Duration(minutes: 5);

/// Sleep that ends at or after this hour belongs to the next day.
const nightEndsAfterHour = 18;

// The day's values (§1.3).

/// A night heart rate needs at least this many samples in the night
/// window; with fewer, the store's resting heart rate stands in.
const nightHeartRateMinimumSamples = 10;

/// A day heart rate needs at least this many samples.
const dayHeartRateMinimumSamples = 30;

/// Without a main sleep the day before, the waking day is taken to start
/// this long before the night's sleep.
const assumedWakingDay = Duration(hours: 16);

/// A plausible range; values outside it are dropped before averaging.
class PlausibleRange {
  const PlausibleRange(this.min, this.max);

  final double min;
  final double max;

  bool contains(double value) => value.isFinite && value >= min && value <= max;
}

/// Heart rate variability, in milliseconds.
const plausibleHrv = PlausibleRange(5, 250);

/// Heart rate while asleep (and the resting rate standing in for it), in
/// beats per minute.
const plausibleNightHeartRate = PlausibleRange(30, 120);

/// Heart rate while awake, in beats per minute. Not in the specification:
/// wide enough for any waking heart rate, it only drops sensor glitches.
const plausibleDayHeartRate = PlausibleRange(30, 220);

/// Breaths per minute.
const plausibleRespiratoryRate = PlausibleRange(6, 30);

/// Blood oxygen saturation, in percent.
const plausibleSpo2 = PlausibleRange(70, 100);

/// Wrist temperature in degrees Celsius. Not in the specification: it
/// only drops readings no skin can have.
const plausibleTemperature = PlausibleRange(25, 43);

/// A temperature's deviation from the device's baseline, in degrees. Not
/// in the specification, for the same reason.
const plausibleTemperatureDeviation = PlausibleRange(-5, 5);

// Baselines (§1.5).

/// The days before today a baseline is built from.
const baselineWindowDays = 60;

/// A baseline needs at least this many valid nights; with fewer the value
/// is shown plainly.
const baselineMinimumNights = 7;

/// From this many valid nights the baseline is ready; below it the app is
/// still learning the lifter's normal.
const baselineReadyNights = 21;

/// The trend is the mean of this many last days against the baseline.
const trendDays = 7;

/// The trend leaves the normal when it is more than this many standard
/// deviations from the mean.
const trendThresholdSd = 0.5;

/// The lowest standard deviation of a baseline, so a quiet fortnight cannot
/// turn a small change into an alarm.
const sdFloorLnHrv = 0.08;
const sdFloorHeartRate = 1.5;
const sdFloorRespiratoryRate = 0.4;
const sdFloorTemperature = 0.15;
const sdFloorSpo2 = 0.5;

/// While learning, the standard deviation is at least this.
const sdLearningLnHrv = 0.15;
const sdLearningHeartRate = 2.5;
