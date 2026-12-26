/// What the phone's health store says about sleep and the body's signals,
/// read for Wellness (docs/WELLNESS.md §1.1). Read only; nothing here is
/// written back.
library;

/// What a sleep sample says the lifter was doing.
enum SleepStage {
  /// Asleep, stage not known (an older watch, a phone, a ring).
  asleep,
  light,
  deep,
  rem,
  awake,

  /// In bed, asleep or not (Apple Health; the iPhone's bedtime).
  inBed,

  /// A Health Connect sleep session as a whole. Counts as asleep only where
  /// its app wrote no stages for it.
  session,
}

/// One sleep sample of one app or device.
class SleepStageSample {
  const SleepStageSample({
    required this.start,
    required this.end,
    required this.stage,
    required this.source,
  });

  final DateTime start;
  final DateTime end;
  final SleepStage stage;

  /// The app or device that wrote it (a bundle id or package name). Nights
  /// of different sources are never added together.
  final String source;
}

/// How heart rate variability was measured. Apple Health stores SDNN,
/// Health Connect RMSSD: the two are never compared or mixed.
enum HrvKind { sdnn, rmssd }

/// A heart rate variability reading, in milliseconds.
class HrvSample {
  const HrvSample(this.at, this.milliseconds, this.kind);

  final DateTime at;
  final double milliseconds;
  final HrvKind kind;
}

/// A reading of a signal over [start] to [end] (the same moment for a
/// point reading): breaths per minute, SpO₂ in percent, VO₂ max in
/// ml/kg/min.
class HealthReading {
  const HealthReading(this.start, this.end, this.value);

  /// A reading of one moment.
  HealthReading.at(DateTime at, double value) : this(at, at, value);

  final DateTime start;
  final DateTime end;
  final double value;
}

/// What a temperature reading is.
enum TemperatureKind {
  /// Degrees Celsius (Apple Health's sleeping wrist temperature).
  celsius,

  /// Degrees Celsius above or below the device's own baseline (Health
  /// Connect's skin temperature).
  deviation,
}

/// A temperature during sleep.
class TemperatureSample {
  const TemperatureSample(this.start, this.end, this.celsius, this.kind);

  final DateTime start;
  final DateTime end;
  final double celsius;
  final TemperatureKind kind;
}

/// Amounts the store totals for a span, counting overlapping apps once.
enum ActivityTotal {
  steps,

  /// Active energy, in kilocalories.
  activeEnergy,
}
