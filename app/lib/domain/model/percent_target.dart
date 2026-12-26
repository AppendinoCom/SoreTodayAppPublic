/// How heavy a planned set is as a share of a one-rep max: `75` or a range,
/// `75-80`. Over 100 is allowed, as for negatives.
///
/// The JSON form is always the label string.
class PercentTarget {
  const PercentTarget(this.min, this.max)
    : assert(min > 0 && min <= max, 'a percent is a positive range');

  final double min;
  final double max;

  /// [raw] as the lifter or a plan writes it: `75`, `72,5`, `75 %`,
  /// `75–80%`. `null` when it is anything but one or two numbers over
  /// zero; a range written the wrong way round is turned.
  static PercentTarget? tryParse(String raw) {
    final match = _form.firstMatch(raw.replaceAll(RegExp(r'[\s%]'), ''));
    if (match == null) return null;
    final from = _number(match.group(1)!);
    final to = match.group(2) == null ? from : _number(match.group(2)!);
    if (from <= 0 || to <= 0) return null;
    return from <= to ? PercentTarget(from, to) : PercentTarget(to, from);
  }

  /// The value of a file; one that is no percent reads as none, so a plan
  /// another client wrote still opens.
  static PercentTarget? fromJson(Object? json) => switch (json) {
    final String text => tryParse(text),
    final num number => tryParse('$number'),
    _ => null,
  };

  static final _form = RegExp(
    r'^(\d{1,3}(?:[.,]\d+)?)(?:[-–](\d{1,3}(?:[.,]\d+)?))?$',
  );

  bool get isRange => min != max;

  /// `75`, `72.5` or `75-80`.
  String get label => isRange ? '${_text(min)}-${_text(max)}' : _text(min);

  String toJson() => label;

  /// The range from the lowest to the highest of [targets]; `null` for
  /// none.
  static PercentTarget? spanning(Iterable<PercentTarget> targets) {
    PercentTarget? all;
    for (final each in targets) {
      all = all == null
          ? each
          : PercentTarget(
              each.min < all.min ? each.min : all.min,
              each.max > all.max ? each.max : all.max,
            );
    }
    return all;
  }

  @override
  bool operator ==(Object other) =>
      other is PercentTarget && other.min == min && other.max == max;

  @override
  int get hashCode => Object.hash(min, max);

  @override
  String toString() => label;
}

double _number(String text) => double.parse(text.replaceAll(',', '.'));

String _text(double value) =>
    value == value.roundToDouble() ? '${value.round()}' : '$value';
