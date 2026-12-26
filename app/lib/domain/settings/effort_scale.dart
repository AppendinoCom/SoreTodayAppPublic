import 'dart:math' as math;

/// The scale a lifter reads and types effort on. Whatever they pick, a set
/// is stored with its reps in reserve, so changing the scale changes no log
/// and no plan.
enum EffortScale {
  /// Reps in reserve: how many more there would have been.
  rir,

  /// Rate of perceived exertion: [rpeMax] with nothing left, one less for
  /// every rep in reserve.
  rpe;

  /// The RPE of a set to failure.
  static const rpeMax = 10;

  /// A stored [rir] on this scale.
  num show(num rir) => _tidy(_turn(math.max(rir, 0)));

  /// The reps in reserve to store for a [value] typed on this scale; `null`
  /// for an empty field. Effort past failure is failure. A low RPE is kept
  /// as it was typed, however rare it is in training.
  num? store(num? value) =>
      value == null ? null : _tidy(math.max(_turn(value), 0));

  /// A range of stored reps in reserve on this scale, its lower end first:
  /// RIR 1-2 is RPE 8-9, so the ends change places.
  (num, num) range(num rirMin, num rirMax) {
    final from = show(rirMin), to = show(rirMax);
    return from <= to ? (from, to) : (to, from);
  }

  /// RIR to this scale and, the same sum, back.
  num _turn(num value) => switch (this) {
    EffortScale.rir => value,
    EffortScale.rpe => rpeMax - value,
  };

  /// [value] without the noise a subtraction leaves behind a decimal, as an
  /// integer when it is a whole number: `8`, not `8.0`.
  static num _tidy(num value) {
    final rounded = (value * 1000).round() / 1000;
    final whole = rounded.round();
    return rounded == whole ? whole : rounded;
  }
}
