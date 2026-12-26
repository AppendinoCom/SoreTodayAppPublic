import '../gym/gym_loads.dart';
import '../plates/plate_loading.dart';
import '../settings/weight_step.dart';
import '../settings/weight_unit.dart';

/// The weights a suggestion may name, and the one place suggested weights
/// are rounded: warm-ups, progression, set extensions, Smart workouts, the
/// one-rep-max table and the watch all go through it. Everything goes in
/// and out in kilograms.
///
/// Which weights, the more specific rule first:
/// 1. the weights the gym says it has for the exercise ([steps] that are
///    `isStated`): its dumbbells, its stack, its plates;
/// 2. on a bar or other plate-loaded equipment, what the plates the gym
///    lists can make: a weight on the picked step when they make it, else
///    the nearest loadable one;
/// 3. the step the lifter picked ([choice], unless `usual`): multiples of
///    it in their unit, so "whole kilos" never names 17.5 or 32.5, on a
///    bar too (the lifter's own or the standard plates do not overrule
///    the step they chose: they may have small plates the app does not
///    know of);
/// 4. the weights only assumed for the gym ([steps] not stated), else the
///    plates of dumbbell handles ([loading]);
/// 5. multiples of the unit's usual step (2.5 kg or 5 lb).
///
/// The old app rounded the stored kilograms to "5" for a lifter in pounds;
/// here a pound lifter gets whole 5 lb steps.
class WeightGrid {
  const WeightGrid(
    this.unit, {
    this.loading,
    this.steps,
    this.choice = SuggestedWeightStep.usual,
  });

  final WeightUnit unit;

  /// The bar and plates of the exercise; `null` rounds to [step] only.
  final PlateLoading? loading;

  /// The weights the gym has for the exercise (its dumbbells, its stack,
  /// its plates); wins over [loading] when given.
  final WeightSteps? steps;

  /// The step of suggestions the lifter picked in the settings.
  final SuggestedWeightStep choice;

  /// The lifter's smallest jump, in kilograms: the step they picked, else
  /// the unit's usual one (2.5 kg or 5 lb). Rules that count in steps
  /// ("one step up", "at most four steps") use it even when the gym or the
  /// plates allow finer or only coarser jumps, so with whole kilos a top
  /// set of 30 kg goes to 31, not 32.5 rounded to 33.
  double get step => _picked ?? unit.toKg(unit.step);

  /// The gym's weights, when they decide alone: without a picked step, or
  /// when the gym states a list that is not plates.
  WeightSteps? get _listed {
    final listed = steps;
    if (listed == null) return null;
    if (_picked == null) return listed;
    return listed.isStated && listed is! PlateSteps ? listed : null;
  }

  /// The lifter's own step in kilograms, when it decides.
  double? get _picked => choice.kilogramsIn(unit);

  /// The plates of dumbbell handles or a bar, without a picked step.
  PlateLoading? get _loading => _picked == null ? loading : null;

  /// With a picked step on plate-loaded equipment whose plates the gym
  /// lists: what those plates can make. A weight on the step is taken when
  /// they make it (61 kg with 0.5 kg plates), else the loadable weight (60
  /// or 62.5 with 1.25 kg).
  WeightSteps? get _plates {
    if (_picked == null) return null;
    final listed = steps;
    return listed is PlateSteps && listed.isStated ? listed : null;
  }

  /// The grid weight closest to [weight], the heavier of two equally close.
  /// Never below zero; with the lifter's own step, a weight over zero is at
  /// least one step (or the lightest the plates make).
  double nearest(num weight) {
    final listed = _listed;
    if (listed != null) return listed.nearest(weight);
    final plates = _plates;
    if (plates != null) {
      return _loadable(plates, _stepNearest(weight)) ?? plates.nearest(weight);
    }
    final loading = _loading;
    if (loading != null) return loading.nearest(weight);
    return _stepNearest(weight);
  }

  /// The heaviest grid weight not over [weight], for one worked out from
  /// the lifter's maximum: better a rep too easy than a set missed. The
  /// lightest there is (the empty bar) when nothing is that light.
  double atMost(num weight) {
    final near = nearest(weight);
    return near <= weight + _slack ? near : below(near) ?? near;
  }

  /// Whether a weight the lifter chose may be suggested back as it is: any
  /// weight without a picked step (the grid is only assumed then), else
  /// only one on the grid, so with whole kilos a past 27.5 kg is not
  /// offered again.
  bool keeps(num weight) =>
      _picked == null || (nearest(weight) - weight).abs() < _gap;

  /// The next grid weight over [weight]; [weight] itself when the plates
  /// cannot make anything heavier.
  double above(num weight) {
    final listed = _listed;
    if (listed != null) {
      return listed.atOrAbove(weight + _gap) ?? weight.toDouble();
    }
    final plates = _plates;
    if (plates != null) {
      return _loadable(plates, _stepAbove(weight)) ??
          plates.atOrAbove(weight + _gap) ??
          weight.toDouble();
    }
    final loading = _loading;
    if (loading != null) return loading.above(weight) ?? weight.toDouble();
    return _stepAbove(weight);
  }

  /// The next grid weight under [weight]; `null` when there is none (the
  /// empty bar, or nothing left to take off).
  double? below(num weight) {
    final listed = _listed;
    if (listed != null) return listed.atOrBelow(weight - _gap);
    final plates = _plates;
    if (plates != null) {
      return _loadable(plates, _stepBelow(weight)) ??
          plates.atOrBelow(weight - _gap);
    }
    final loading = _loading;
    if (loading != null) return loading.below(weight);
    return _stepBelow(weight);
  }

  double _stepNearest(num weight) {
    final count = (weight / step + _slack).round();
    if (count <= 0) return _picked != null && weight > 0 ? step : 0;
    return _tidy(count * step);
  }

  double _stepAbove(num weight) =>
      _tidy(((weight / step + _slack).floor() + 1) * step);

  double? _stepBelow(num weight) {
    final count = (weight / step - _slack).ceil() - 1;
    return count < 0 ? null : _tidy(count * step);
  }

  /// [weight] when [plates] can make it.
  static double? _loadable(WeightSteps plates, double? weight) {
    if (weight == null) return null;
    return (plates.nearest(weight) - weight).abs() < _gap ? weight : null;
  }

  /// Rids a multiple of the lifter's own step of float noise, to the gram.
  double _tidy(double kilograms) =>
      _picked == null ? kilograms : (kilograms * 1000).roundToDouble() / 1000;

  /// Absorbs the noise of a pound value that went through kilograms.
  static const _slack = 1e-6;

  /// Past the tolerance of [WeightSteps], so the next weight is a new one.
  static const _gap = 0.02;
}
