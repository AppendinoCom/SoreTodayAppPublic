import '../library/equipment.dart';
import '../model/exercise.dart';
import '../plates/bar_kind.dart';
import '../plates/plate_loading.dart';
import '../settings/app_prefs.dart';
import 'equipment_catalogue.dart';
import 'equipment_needs.dart';
import 'gym.dart';
import 'kettlebell_pairs.dart';

/// The weights an exercise can really be loaded with in a gym, to round a
/// suggested weight to. All kilograms.
abstract interface class WeightSteps {
  /// The heaviest weight there not above [weight]; `null` below the
  /// lightest.
  double? atOrBelow(num weight);

  /// The lightest weight there not below [weight]; `null` above the
  /// heaviest.
  double? atOrAbove(num weight);

  /// The weight there closest to [weight], the heavier of two equally
  /// close ones.
  double nearest(num weight);

  /// Whether the gym itself said these are its weights. Weights it only
  /// assumes (the usual dumbbells, a usual stack, the lifter's own plates)
  /// give way to a step the lifter picked (`SuggestedWeightStep`).
  bool get isStated;
}

/// A fixed list of weights: dumbbells, kettlebells, a machine stack.
class ListedWeights implements WeightSteps {
  ListedWeights(Iterable<num> weights, {this.isStated = true})
    : weights = [for (final w in weights) w.toDouble()]..sort();

  final List<double> weights;

  @override
  final bool isStated;

  static const _tolerance = 0.01;

  @override
  double? atOrBelow(num weight) {
    double? best;
    for (final w in weights) {
      if (w <= weight + _tolerance) best = w;
    }
    return best;
  }

  @override
  double? atOrAbove(num weight) {
    for (final w in weights) {
      if (w >= weight - _tolerance) return w;
    }
    return null;
  }

  @override
  double nearest(num weight) {
    final lower = atOrBelow(weight);
    final upper = atOrAbove(weight);
    if (lower == null) return upper ?? weight.toDouble();
    if (upper == null) return lower;
    return upper - weight <= weight - lower ? upper : lower;
  }
}

/// A bar or a plate-loaded machine and the plates of the gym.
class PlateSteps implements WeightSteps {
  PlateSteps(this.loading, {this.isStated = true});

  final PlateLoading loading;

  @override
  final bool isStated;

  @override
  double? atOrBelow(num weight) => loading.atOrBelow(weight);

  @override
  double? atOrAbove(num weight) => loading.atOrAbove(weight);

  @override
  double nearest(num weight) => loading.nearest(weight);
}

/// The weights [exercise] can be loaded with in [gym], or `null` when the
/// gym says nothing that would limit them (bodyweight, bands, an exercise
/// the gym cannot do). The bar and plates are the gym's own, else the
/// lifter's [settings].
WeightSteps? weightStepsFor(
  Exercise exercise,
  Gym gym, {
  PlatesConfig settings = const PlatesConfig(),
}) {
  final listed = exercise.equipment.toSet();
  final weights = gym.weights;
  final plates = weights.platesOr(settings);
  final platesStated = weights.plates != null;
  bool has(String id) => gym.has(id);
  if (listed.contains(Equipment.kettlebell) && has(GymItem.kettlebell)) {
    // A bell in each hand: only weights the gym has two of. With none
    // twice, the bells it has are still better than made-up ones.
    final pairs = holdsTwoKettlebells(exercise)
        ? weights.kettlebellsWith(2)
        : null;
    if (pairs != null && pairs.isNotEmpty) return ListedWeights(pairs);
    return ListedWeights(
      weights.kettlebellsOrUsual,
      isStated: weights.kettlebells != null,
    );
  }
  if (listed.contains(Equipment.dumbbell)) {
    if (has(GymItem.dumbbell) || has(GymItem.adjustableDumbbells)) {
      return ListedWeights(
        weights.dumbbellsOrUsual,
        isStated: weights.dumbbells != null,
      );
    }
    if (has(GymItem.dumbbellHandles)) {
      return PlateSteps(
        PlateLoading.of(BarKind.dumbbell, plates),
        isStated: platesStated,
      );
    }
    return null;
  }
  final machine = _machineOf(exercise, gym);
  if (machine != null) {
    return machine.weights == WeightKind.stack
        ? ListedWeights(
            weights.stackOrUsual.weights,
            isStated: weights.stack != null,
          )
        : PlateSteps(
            PlateLoading(barWeight: 0, plates: plates.plates),
            isStated: platesStated,
          );
  }
  final bar = detectBarKind(exercise.storedName, equipment: exercise.equipment);
  if (bar == null || bar == BarKind.dumbbell) return null;
  return PlateSteps(PlateLoading.of(bar, plates), isStated: platesStated);
}

/// The machine or cable of the gym [exercise] is done on, if it is.
CatalogueItem? _machineOf(Exercise exercise, Gym gym) {
  for (final need in needsOf(exercise)) {
    for (final id in need.anyOf) {
      final item = catalogueItem(id);
      if (item == null || !gym.has(id)) continue;
      final isMachine =
          item.category == EquipmentCategory.machines ||
          item.category == EquipmentCategory.cable;
      if (isMachine && item.carriesWeights) return item;
    }
  }
  return null;
}
