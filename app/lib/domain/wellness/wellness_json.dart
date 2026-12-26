/// Lenient readers of the stored wellness document: a value of the wrong
/// type reads as missing, so a document written by a newer app (or synced
/// from another device) never fails to load.
library;

int? jsonInt(Object? value) => switch (value) {
  final int number => number,
  final double number when number.isFinite => number.round(),
  _ => null,
};

double? jsonDouble(Object? value) => switch (value) {
  final num number when number.isFinite => number.toDouble(),
  _ => null,
};

DateTime? jsonMoment(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;

/// The value of [values] named [name]; `null` for none.
T? jsonEnum<T extends Enum>(List<T> values, Object? name) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  return null;
}

/// [value] rounded to [digits] decimals, so the same reading always stores
/// the same text and a refresh can tell an unchanged day.
double? rounded(double? value, [int digits = 2]) {
  if (value == null) return null;
  final factor = switch (digits) {
    0 => 1,
    1 => 10,
    _ => 100,
  };
  return (value * factor).roundToDouble() / factor;
}
