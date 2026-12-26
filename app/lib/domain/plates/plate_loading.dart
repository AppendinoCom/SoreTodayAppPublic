import '../settings/app_prefs.dart';
import 'bar_kind.dart';

/// So many plates of one size.
class PlateCount {
  const PlateCount(this.plate, this.count);

  /// The plate's weight in kilograms.
  final double plate;
  final int count;

  @override
  bool operator ==(Object other) =>
      other is PlateCount && other.plate == plate && other.count == count;

  @override
  int get hashCode => Object.hash(plate, count);

  @override
  String toString() => '$count x $plate';
}

/// A bar and the plate sizes that go on it: knows every weight that can be
/// loaded and which plates make it. All weights are kilograms.
///
/// The configured plates are sizes, not a stock: any number of each may be
/// used, as in the old app. A limited count per size would come in as a
/// second list next to [plates]; [_extend] would then walk the sizes one
/// after another (a bounded knapsack, each size used at most its count)
/// instead of trying every size at every weight, and nothing else here
/// would change.
///
/// Loads are found exactly (the fewest plates that make the weight), not
/// greedily: with 25 and 20 kg plates the old app could not make 40 a side.
class PlateLoading {
  PlateLoading({
    required num barWeight,
    required Iterable<num> plates,
    this.sides = 2,
  }) : assert(sides > 0, 'plates go on at least one side'),
       barWeight = barWeight.toDouble(),
       plates = ({
         for (final plate in plates)
           if (_grams(plate) > 0) plate.toDouble(),
       }.toList()..sort((a, b) => b.compareTo(a)));

  factory PlateLoading.of(BarKind bar, PlatesConfig config) => PlateLoading(
    barWeight: bar.weightIn(config),
    plates: config.plates,
    sides: bar.sides,
  );

  /// The empty bar.
  final double barWeight;

  /// How many places the plates are split between evenly.
  final int sides;

  /// The distinct plate sizes, heaviest first.
  final List<double> plates;

  /// Two weights this close (10 g) are the same weight: a pound value
  /// stored in kilograms does not land on the gram.
  static const _tolerance = 10;

  /// The heaviest single side that is looked at, far above any bar.
  static const _maxSide = 1000000;

  late final List<int> _sizes = [for (final plate in plates) _grams(plate)];

  /// All sizes are multiples of this many grams, so the table below is
  /// counted in it and stays short.
  late final int _unit = _sizes.fold(0, (a, b) => a.gcd(b));

  /// The fewest plates that make `index * _unit` grams on one side, or -1
  /// when no combination does.
  final List<int> _fewest = [0];

  /// The plate put on last to get there.
  final List<int> _lastPlate = [0];

  /// The heaviest loadable weight not above [weight]; `null` below the bar.
  double? atOrBelow(num weight) {
    final spare = _grams(weight) + _tolerance - _grams(barWeight);
    if (spare < 0) return null;
    return _total(_reachableDown((spare ~/ sides).clamp(0, _maxSide)));
  }

  /// The lightest loadable weight not below [weight]; `null` when there are
  /// no plates to get there.
  double? atOrAbove(num weight) {
    final missing = _grams(weight) - _tolerance - _grams(barWeight);
    if (missing <= 0) return barWeight;
    if (_sizes.isEmpty) return null;
    final side = _reachableUp(((missing + sides - 1) ~/ sides));
    return side == null ? null : _total(side);
  }

  /// The next loadable weight under [weight].
  double? below(num weight) => atOrBelow(weight - 2 * _step);

  /// The next loadable weight over [weight].
  double? above(num weight) => atOrAbove(weight + 2 * _step);

  /// The loadable weight closest to [weight], the heavier of two equally
  /// close ones; never less than the bar.
  double nearest(num weight) {
    final lower = atOrBelow(weight);
    final upper = atOrAbove(weight);
    if (lower == null) return upper ?? barWeight;
    if (upper == null) return lower;
    return upper - weight <= weight - lower ? upper : lower;
  }

  /// The plates of one side that make the loadable weight [loaded],
  /// heaviest first. Empty for a weight that cannot be loaded exactly.
  List<PlateCount> platesFor(num loaded) {
    final spare = _grams(loaded) - _grams(barWeight);
    if (spare <= 0 || _sizes.isEmpty) return const [];
    final side = (spare / sides).round();
    var index = (side / _unit).round();
    if ((index * _unit - side).abs() > _tolerance) return const [];
    _extend(index);
    if (index >= _fewest.length || _fewest[index] < 0) return const [];
    final counts = <int, int>{};
    while (index > 0) {
      final plate = _lastPlate[index];
      counts.update(plate, (count) => count + 1, ifAbsent: () => 1);
      index -= plate ~/ _unit;
    }
    return [
      for (final (i, size) in _sizes.indexed)
        if (counts.containsKey(size)) PlateCount(plates[i], counts[size]!),
    ];
  }

  static const _step = _tolerance / 1000;

  double _total(int sideGrams) =>
      (_grams(barWeight) + sideGrams * sides) / 1000;

  /// The heaviest side of at most [maxGrams] that plates can make.
  int _reachableDown(int maxGrams) {
    if (_sizes.isEmpty) return 0;
    var index = maxGrams ~/ _unit;
    _extend(index);
    while (_fewest[index] < 0) {
      index--;
    }
    return index * _unit;
  }

  /// The lightest side of at least [minGrams] that plates can make. One is
  /// always found within a smallest plate above a reachable weight.
  int? _reachableUp(int minGrams) {
    if (minGrams > _maxSide) return null;
    final first = (minGrams + _unit - 1) ~/ _unit;
    final last = first + _sizes.last ~/ _unit;
    _extend(last);
    for (var index = first; index <= last; index++) {
      if (_fewest[index] >= 0) return index * _unit;
    }
    return null;
  }

  /// Fills the table up to [index]. Every weight is tried with every size
  /// on top of a lighter reachable weight; the heavier size wins a tie.
  void _extend(int index) {
    for (var at = _fewest.length; at <= index; at++) {
      var fewest = -1;
      var lastPlate = 0;
      for (final size in _sizes) {
        final from = at - size ~/ _unit;
        if (from < 0 || _fewest[from] < 0) continue;
        if (fewest < 0 || _fewest[from] + 1 < fewest) {
          fewest = _fewest[from] + 1;
          lastPlate = size;
        }
      }
      _fewest.add(fewest);
      _lastPlate.add(lastPlate);
    }
  }
}

int _grams(num kilograms) => (kilograms * 1000).round();
