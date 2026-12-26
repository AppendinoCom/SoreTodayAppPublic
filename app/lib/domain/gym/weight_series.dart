/// A gym's fixed weights (dumbbells, kettlebells) seen as a regular
/// series, lightest to heaviest in even steps, plus the odd weights that
/// do not fit it. All kilograms.
///
/// The list of weights stays what is stored: [detect] reads a series out
/// of a list and [toList] gives the very same list back, also for lists
/// that are not regular at all and for pounds kept in kilograms.
class WeightSeries {
  const WeightSeries({
    required this.lightest,
    required this.heaviest,
    required this.step,
    this.extras = const [],
    this.anchors = const [],
  });

  /// Two weights this close are the same weight (pounds kept in
  /// kilograms round apart by a gram or so).
  static const double tolerance = 0.0025;

  /// The longest series [toList] writes out, so a tiny step cannot run
  /// away.
  static const int maxLength = 200;

  final double lightest;
  final double heaviest;
  final double step;

  /// Weights outside the series, lightest first.
  final List<double> extras;

  /// Exact weights a value of the series is snapped to when it is within
  /// [tolerance]: the stored ones, and the ones the lifter picks from.
  final List<double> anchors;

  /// The regular weights, lightest first.
  List<double> get regular {
    if (step <= 0 || heaviest < lightest) return [lightest];
    final values = <double>[];
    for (var i = 0; i < maxLength; i++) {
      final kg = lightest + i * step;
      if (kg > heaviest + tolerance) break;
      values.add(_snap(kg));
    }
    return values;
  }

  /// Every weight, lightest first, each once.
  List<double> toList() {
    final all = <double>[...regular];
    for (final kg in extras) {
      if (!all.any((w) => (w - kg).abs() < tolerance)) all.add(kg);
    }
    return all..sort();
  }

  WeightSeries copyWith({
    double? lightest,
    double? heaviest,
    double? step,
    List<double>? extras,
  }) {
    var low = lightest ?? this.lightest;
    var high = heaviest ?? this.heaviest;
    // A new lightest above the heaviest takes the heaviest along, and
    // the other way round.
    if (high < low) {
      if (lightest != null) {
        high = low;
      } else {
        low = high;
      }
    }
    final next = WeightSeries(
      lightest: low,
      heaviest: high,
      step: step ?? this.step,
      extras: extras ?? this.extras,
      anchors: anchors,
    );
    // The heaviest is always a weight of the series itself.
    return WeightSeries(
      lightest: low,
      heaviest: next.regular.last,
      step: next.step,
      extras: next.extras,
      anchors: anchors,
    );
  }

  /// The weights the series can end at, from the lightest up to [max].
  List<double> heaviestChoices(double max) =>
      copyWith(heaviest: max < lightest ? lightest : max).regular;

  /// [weights] as the longest regular series in them (at least three
  /// weights) plus the rest; `null` when no three weights are evenly
  /// spaced. [choices] are anchors as well, for later edits.
  static WeightSeries? detect(
    List<double> weights, {
    List<double> choices = const [],
  }) {
    final sorted = [...weights]..sort();
    final best = _longestRun(sorted);
    if (best == null) return null;
    final (start, step, length) = best;
    final lightest = sorted[start];
    final run = <double>[];
    for (var i = 0; i < length; i++) {
      run.add(_closest(sorted, lightest + i * step)!);
    }
    return WeightSeries(
      lightest: lightest,
      heaviest: run.last,
      step: step,
      extras: [
        for (final kg in sorted)
          if (!run.contains(kg)) kg,
      ],
      anchors: [...sorted, ...choices],
    );
  }

  /// The start index, step and length of the longest evenly spaced run;
  /// ties go to the lighter start, then the smaller step.
  static (int, double, int)? _longestRun(List<double> sorted) {
    final steps = <double>{
      for (var i = 1; i < sorted.length; i++)
        if (sorted[i] - sorted[i - 1] > tolerance) sorted[i] - sorted[i - 1],
    }.toList()..sort();
    (int, double, int)? best;
    for (var start = 0; start < sorted.length; start++) {
      for (final step in steps) {
        var length = 1;
        while (_closest(sorted, sorted[start] + length * step) != null) {
          length++;
        }
        if (length >= 3 && (best == null || length > best.$3)) {
          best = (start, step, length);
        }
      }
    }
    return best;
  }

  static double? _closest(List<double> list, double kg) {
    for (final w in list) {
      if ((w - kg).abs() < tolerance) return w;
    }
    return null;
  }

  double _snap(double kg) =>
      _closest(anchors, kg) ?? (kg * 1000).roundToDouble() / 1000;
}
