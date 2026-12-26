/// How many repetitions a planned set asks for.
///
/// Either a number or a range (`8`, `8-10`), or free text the plan uses
/// instead of a count (`AMRAP`, `to failure`, `4, 6, 8`). The JSON form is
/// always the label string.
class RepTarget {
  const RepTarget._(this.min, this.max, this.text);

  const RepTarget.range(int this.min, int this.max) : text = null;

  const RepTarget.text(String this.text) : min = null, max = null;

  factory RepTarget.parse(String raw) {
    final trimmed = raw.trim();
    final single = _single.firstMatch(trimmed);
    if (single != null) {
      final count = int.parse(single.group(1)!);
      return RepTarget._(count, count, null);
    }
    final range = _range.firstMatch(trimmed);
    if (range != null) {
      final low = int.parse(range.group(1)!);
      final high = int.parse(range.group(2)!);
      if (low <= high) return RepTarget._(low, high, null);
    }
    return RepTarget._(null, null, trimmed);
  }

  static final _single = RegExp(r'^(\d+)$');
  static final _range = RegExp(r'^(\d+)-(\d+)$');

  final int? min;
  final int? max;
  final String? text;

  bool get isNumeric => text == null;

  String get label => text ?? (min == max ? '$min' : '$min-$max');

  String toJson() => label;

  @override
  bool operator ==(Object other) => other is RepTarget && other.label == label;

  @override
  int get hashCode => label.hashCode;

  @override
  String toString() => label;
}
