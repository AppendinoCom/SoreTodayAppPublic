import 'weight_unit.dart';

/// How finely suggested weights go (tips, warm-ups, progression, Smart
/// workouts, the watch). Only suggestions: the lifter can still type any
/// weight, and nothing logged changes.
///
/// [usual] keeps the app's own rounding: the weights the gym has, else the
/// lifter's bar and plates, else 2.5 kg (5 lb). The others round every
/// suggestion to a fixed step in the lifter's unit, for dumbbells that go
/// in whole kilos or a stack with small add-on plates.
enum SuggestedWeightStep {
  usual(null, null),
  fine(0.5, 1),
  whole(1, 2.5),
  coarse(2.5, 5);

  const SuggestedWeightStep(this._kgStep, this._lbStep);

  final double? _kgStep;
  final double? _lbStep;

  /// The step as the lifter sees it, in [unit]; `null` for [usual].
  double? stepIn(WeightUnit unit) => switch (unit) {
    WeightUnit.kg => _kgStep,
    WeightUnit.lb => _lbStep,
  };

  /// The step in kilograms for a lifter in [unit]; `null` for [usual].
  double? kilogramsIn(WeightUnit unit) {
    final shown = stepIn(unit);
    return shown == null ? null : unit.toKg(shown);
  }
}
