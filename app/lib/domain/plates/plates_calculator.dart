import '../settings/app_prefs.dart';
import '../settings/weight_unit.dart';
import 'bar_kind.dart';
import 'plate_loading.dart';

export 'bar_kind.dart';
export 'plate_loading.dart';

/// How to load a target weight: the plates, what they add up to and the
/// loadable weights around it. Every `...Kg` field is in kilograms, the way
/// weights are stored; [shown] turns one into the lifter's unit.
class PlateBreakdown {
  const PlateBreakdown({
    required this.unit,
    required this.targetKg,
    required this.barKg,
    required this.sides,
    required this.perSide,
    required this.loadedKg,
    required this.belowKg,
    required this.aboveKg,
  });

  final WeightUnit unit;
  final double targetKg;

  /// The empty bar (or dumbbell handle); 0 without a bar.
  final double barKg;

  /// 2 for a bar or a dumbbell, 1 for a single stack of plates.
  final int sides;

  /// The plates of one side, heaviest first. Empty for the bar alone.
  final List<PlateCount> perSide;

  /// What the bar weighs with [perSide] on: the heaviest loadable weight
  /// that is not above the target, and never less than the empty bar.
  final double loadedKg;

  /// The next loadable weight under the target, if there is one.
  final double? belowKg;

  /// The next loadable weight over the target, if there is one.
  final double? aboveKg;

  /// [loadedKg] minus the target: negative when the plates fall short,
  /// positive when the target is lighter than the bar.
  double get differenceKg => loadedKg - targetKg;

  /// Whether the target can be loaded as asked.
  bool get isExact => differenceKg.abs() < 0.011;

  bool get isBarOnly => perSide.isEmpty;

  /// A kilogram value of this breakdown (a plate, the bar, a weight) as
  /// the lifter sees it.
  double shown(num kilograms) => unit.fromKg(kilograms);

  /// [differenceKg] between the two weights as the lifter sees them.
  double get shownDifference =>
      ((shown(loadedKg) - shown(targetKg)) * 10).round() / 10;
}

/// Works out how to load [target], given in [unit] as the lifter typed it,
/// on a [bar] with the lifter's plates.
///
/// For [BarKind.dumbbell] the target is the weight of one dumbbell.
PlateBreakdown calculatePlates(
  num target, {
  required BarKind bar,
  required PlatesConfig config,
  WeightUnit unit = WeightUnit.kg,
}) => breakDownPlates(
  unit.toKg(target),
  loading: PlateLoading.of(bar, config),
  unit: unit,
);

/// [calculatePlates] for a target in kilograms and any [loading], such as
/// a bar of an unusual weight.
PlateBreakdown breakDownPlates(
  num targetKg, {
  required PlateLoading loading,
  WeightUnit unit = WeightUnit.kg,
}) {
  final loaded = loading.atOrBelow(targetKg) ?? loading.barWeight;
  return PlateBreakdown(
    unit: unit,
    targetKg: targetKg.toDouble(),
    barKg: loading.barWeight,
    sides: loading.sides,
    perSide: loading.platesFor(loaded),
    loadedKg: loaded,
    belowKg: loading.below(targetKg),
    aboveKg: loading.above(targetKg),
  );
}
