import '../tips/weight_grid.dart';

/// How many weights the watch's wheel offers beyond the lightest and the
/// heaviest weight an exercise starts from today.
const wheelReach = 12;

/// The most weights a wheel ever holds, so a payload stays small even
/// when the starting weights lie far apart (a light warm-up, a heavy top
/// set).
const wheelMost = 80;

/// The weights the watch's weight wheel offers for one exercise, in
/// kilograms, lightest first (`crownWeights` in docs/watch/protocol.md).
///
/// They come from [grid], the same `WeightGrid` the phone's tips round to,
/// so the wheel offers exactly the weights the tips may name: the gym's
/// dumbbells, kettlebells and stack, what the plates make on a bar, the
/// step the lifter picked, kg or lb. The watch does no weight maths.
///
/// [anchors] are the weights the sets of the exercise start from today
/// (suggested, last time, logged). Each is in the list as it is, even off
/// the grid, so a set never starts on a weight the wheel cannot show. The
/// list runs from [wheelReach] grid weights under the lightest to
/// [wheelReach] over the heaviest.
///
/// With [withZero] (a bodyweight exercise) `0` is the lightest: no added
/// weight. A bodyweight exercise with no weight anywhere has no wheel:
/// empty.
List<double> wheelWeights(
  WeightGrid grid,
  Iterable<num> anchors, {
  bool withZero = false,
}) {
  final starts = [
    for (final a in anchors)
      if (a > 0) _gram(a),
  ]..sort();
  if (starts.isEmpty && withZero) return const [];
  final found = <double>[...starts];
  if (withZero) found.add(0);
  final low = starts.isEmpty ? 0.0 : grid.nearest(starts.first);
  final high = starts.isEmpty ? 0.0 : starts.last;
  if (low > 0) found.add(_gram(low));
  var down = low;
  for (var i = 0; i < wheelReach; i++) {
    final below = grid.below(down);
    if (below == null || below <= 0 || below >= down) break;
    found.add(_gram(down = below));
  }
  var up = low;
  var past = 0;
  for (var i = 0; past < wheelReach && i < _longestWalk; i++) {
    final above = grid.above(up);
    if (above <= up) break;
    found.add(_gram(up = above));
    if (up > high + _same) past++;
  }
  return _trimmed(_distinct(found, starts), starts);
}

/// Sorted, each weight once; a weight within a gram of another is the
/// same, and a starting weight wins over a grid weight next to it.
List<double> _distinct(List<double> weights, List<double> starts) {
  bool isStart(double w) => starts.contains(w);
  final sorted = [...weights]..sort();
  final out = <double>[];
  for (final w in sorted) {
    if (out.isNotEmpty && (w - out.last).abs() < _same) {
      if (isStart(w)) out.last = w;
    } else {
      out.add(w);
    }
  }
  return out;
}

/// At most [wheelMost] weights: when the starting weights lie too far
/// apart for one wheel, the weights nearest a starting weight (counted in
/// places on the wheel) are kept, so every set has its neighbours.
List<double> _trimmed(List<double> weights, List<double> starts) {
  if (weights.length <= wheelMost || starts.isEmpty) {
    return weights.length <= wheelMost
        ? weights
        : weights.sublist(0, wheelMost);
  }
  final at = [
    for (final s in starts) weights.indexWhere((w) => (w - s).abs() < _same),
  ];
  int away(int i) =>
      at.map((a) => (a - i).abs()).reduce((a, b) => a < b ? a : b);
  final order = List.generate(weights.length, (i) => i)
    ..sort((a, b) {
      final by = away(a).compareTo(away(b));
      return by != 0 ? by : a.compareTo(b);
    });
  return [for (final i in order.take(wheelMost)) weights[i]]..sort();
}

double _gram(num kg) => (kg * 1000).roundToDouble() / 1000;

/// Enough steps for any real span (0.5 kg steps up to 500 kg).
const _longestWalk = 1000;

/// Under a gram: the same weight seen through two units.
const _same = 0.005;
