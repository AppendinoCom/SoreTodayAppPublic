/// The numbers of the biological age (docs/WELLNESS.md part 9). Starting
/// values from the spec, named so they can be tuned without touching the
/// logic. Every factor is in years.
abstract final class AgeRules {
  /// The sum of the factors is held within ± this many years.
  static const mostYears = 12.0;

  /// The days sleep, heart and stress are averaged over, the day looked
  /// at included.
  static const habitDays = 30;

  /// The days activity and strength are counted over, as weeks.
  static const trainingDays = 14;

  /// Days with a sleep value needed before there is an estimate.
  static const minimumSleepNights = 7;

  /// The decimals a factor is rounded to before the sum, as in the spec's
  /// worked examples.
  static const factorDecimals = 2;

  // Sleep: mean time asleep, hours.
  static const sleepShortUnder = 7.0;
  static const sleepShortPerHour = 1.2;
  static const sleepLongOver = 9.0;
  static const sleepLongPerHour = 0.8;
  static const sleepInRange = -0.6;

  // Resting heart rate: the 30-day mean of night heart rate, bpm.
  static const heartRatePivot = 62.0;
  static const heartRatePerBeat = 0.15;
  static const heartRateLeast = -3.0;
  static const heartRateMost = 4.0;

  // HRV: the 30-day mean against `62 − 0.55 × (age − 20)` ms.
  static const hrvAt20 = 62.0;
  static const hrvAgeFrom = 20;
  static const hrvPerYearOfAge = 0.55;
  static const hrvPerMs = 0.06;
  static const hrvLeast = -3.0;
  static const hrvMost = 3.0;

  // Activity: minutes of logged training a week, highest step first.
  static const activitySteps = [(300.0, -2.5), (150.0, -1.5), (75.0, 0.0)];
  static const activityUnder = 1.5;

  // Strength: days with lifting a week, highest step first.
  static const strengthSteps = [(2.0, -1.0), (1.0, -0.3)];
  static const strengthUnder = 0.5;

  // Stress: the mean check-in answer, 1 to 5.
  static const stressHighFrom = 4.0;
  static const stressHigh = 1.0;
  static const stressRaisedOver = 2.0;
  static const stressRaised = 0.2;
  static const stressLow = -0.5;
}
