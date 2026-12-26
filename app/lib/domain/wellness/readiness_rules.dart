/// The weights and thresholds of Readiness (docs/WELLNESS.md part 3) and
/// of the Strain target (§4.2). Starting values to tune on real data
/// ("Decisions the owner can change", 4); every rule reads them from here.
abstract final class ReadinessRules {
  /// `z` is held within ± this before it becomes points.
  static const zLimit = 3.0;

  /// `points(z) = 100 / (1 + e^(−slope × (z + shift)))`.
  static const curveSlope = 1.25;
  static const curveShift = 0.5;

  /// The weights of the four parts; a missing part drops out and the
  /// others scale up.
  static const hrvWeight = 0.36;
  static const nightHrWeight = 0.16;
  static const sleepWeight = 0.28;
  static const bodyWeight = 0.20;

  /// The score is held within these.
  static const lowest = 1;
  static const highest = 100;

  // Warnings: points off only when a signal leaves its normal range the
  // wrong way.

  /// Breathing: `4 × (z − 1.5)`, at most 8.
  static const breathingPerSd = 4.0;
  static const breathingFromSd = 1.5;
  static const breathingMost = 8.0;

  /// Temperature: `10 × (°C above mean − 0.4)`, at most 8.
  static const temperaturePerDegree = 10.0;
  static const temperatureFromDegrees = 0.4;
  static const temperatureMost = 8.0;

  /// SpO₂: `3 × (points under mean − 1.5)`, at most 6.
  static const spo2PerPoint = 3.0;
  static const spo2FromPoints = 1.5;
  static const spo2Most = 6.0;

  /// All warnings together take off at most this.
  static const warningsMost = 15.0;

  /// The day carries `bodySignalsOff` from this many points of warnings,
  /// or when two warnings fire while the night heart rate's `z` is at or
  /// under [signalsOffHeartZ].
  static const signalsOffPoints = 8.0;
  static const signalsOffHeartZ = -1.0;

  /// Without either heart part: 0.5 off for each point of yesterday's
  /// Strain above 70, at most 15.
  static const loadPenaltyFrom = 70.0;
  static const loadPenaltyPerPoint = 0.5;
  static const loadPenaltyMost = 15.0;

  /// The lower ends of the bands High and Moderate.
  static const highFrom = 67;
  static const moderateFrom = 34;

  /// The Strain to aim for in each band (§4.2): High 55–75, Moderate
  /// 40–60, Low up to 35.
  static const highTarget = (low: 55.0, high: 75.0);
  static const moderateTarget = (low: 40.0, high: 60.0);
  static const lowTarget = (low: 0.0, high: 35.0);

  /// Sleep debt over this many minutes gives the card its line (§3.4).
  static const sleepDebtLineMinutes = 120.0;

  /// Days of Readiness the page charts, and the three-day mean behind
  /// "…and you are not recovering well" (§4.3).
  static const historyDays = 30;
  static const recoveringDays = 3;
  static const recoveringBelow = 50.0;

  /// Go lighter (§3.4): one working set fewer on a lift with at least
  /// this many.
  static const lighterFromSets = 3;
}
