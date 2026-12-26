import '../settings/weight_unit.dart';
import '../week_plan/calendar_day.dart';

/// What a body measurement measures. Lengths are stored in centimetres,
/// body fat in percent. [wire] is the name on the server and in the API.
enum MeasurementKind {
  bodyFat('body_fat'),
  neck('neck'),
  shoulders('shoulders'),
  chest('chest'),
  waist('waist'),
  hips('hips'),
  bicepsLeft('biceps_left'),
  bicepsRight('biceps_right'),
  forearmLeft('forearm_left'),
  forearmRight('forearm_right'),
  thighLeft('thigh_left'),
  thighRight('thigh_right'),
  calfLeft('calf_left'),
  calfRight('calf_right');

  const MeasurementKind(this.wire);

  final String wire;

  /// Body fat is a share, every other kind a length.
  bool get isLength => this != bodyFat;

  static final Map<String, MeasurementKind> _byWire = {
    for (final kind in values) kind.wire: kind,
  };

  /// The kind of a wire name; `null` for one this app does not know.
  static MeasurementKind? ofWire(String wire) => _byWire[wire];
}

/// The unit a length is shown and typed in: centimetres with kilograms,
/// inches with pounds. Lengths are always stored in centimetres.
enum LengthUnit {
  cm(1),
  inch(1 / 2.54);

  const LengthUnit(this._perCm);

  final double _perCm;

  /// The length unit that goes with the lifter's weight unit.
  static LengthUnit of(WeightUnit unit) => unit == WeightUnit.kg ? cm : inch;

  /// A stored length as the lifter sees it, to one decimal.
  double fromCm(num centimetres) => _round(centimetres * _perCm);

  /// What the lifter typed, as it is stored.
  double toCm(num shown) => shown / _perCm;

  static double _round(double value) => (value * 10).round() / 10;
}

/// One measurement of the lifter's body on a day. A day has at most one of
/// each kind.
class Measurement {
  const Measurement({
    required this.id,
    required this.day,
    required this.kind,
    required this.value,
  });

  final String id;
  final CalendarDay day;
  final MeasurementKind kind;

  /// Centimetres for a length, percent for body fat.
  final double value;

  Measurement copyWith({CalendarDay? day, double? value}) => Measurement(
    id: id,
    day: day ?? this.day,
    kind: kind,
    value: value ?? this.value,
  );

  /// `null` for a kind this app does not know, or a broken entry.
  static Measurement? fromJson(Map<String, Object?> json) {
    final kind = MeasurementKind.ofWire(json['kind'] as String? ?? '');
    final value = json['value'];
    final day = json['day'];
    if (kind == null || value is! num || day is! String) return null;
    return Measurement(
      id: json['id']! as String,
      day: CalendarDay.parse(day),
      kind: kind,
      value: value.toDouble(),
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'day': day.toIso(),
    'kind': kind.wire,
    'value': value,
  };
}

/// The value of [kind] as the lifter sees it in [unit].
double shownValue(MeasurementKind kind, WeightUnit unit, double stored) =>
    kind.isLength
    ? LengthUnit.of(unit).fromCm(stored)
    : (stored * 10).round() / 10;

/// What the lifter typed for [kind] in [unit], as it is stored; `null` for
/// anything that is not a sensible value (a length of 1 to 300 cm, body fat
/// of 1 to 75 %).
double? parseMeasurement(String text, MeasurementKind kind, WeightUnit unit) {
  final typed = double.tryParse(text.trim().replaceAll(',', '.'));
  if (typed == null || !typed.isFinite) return null;
  final stored = kind.isLength ? LengthUnit.of(unit).toCm(typed) : typed;
  final (low, high) = kind.isLength ? (1.0, 300.0) : (1.0, 75.0);
  return stored < low || stored > high ? null : stored;
}

/// Every measurement of [kind], oldest first.
List<Measurement> historyOf(
  Iterable<Measurement> measurements,
  MeasurementKind kind,
) => [
  for (final measurement in measurements)
    if (measurement.kind == kind) measurement,
]..sort((a, b) => a.day.compareTo(b.day));

/// The latest measurement of every kind measured, in the order of
/// [MeasurementKind].
Map<MeasurementKind, Measurement> latestByKind(
  Iterable<Measurement> measurements,
) {
  final latest = <MeasurementKind, Measurement>{};
  for (final measurement in measurements) {
    final known = latest[measurement.kind];
    if (known == null || measurement.day.isAfter(known.day)) {
      latest[measurement.kind] = measurement;
    }
  }
  return {for (final kind in MeasurementKind.values) kind: ?latest[kind]};
}

/// The change of the latest measurement of [kind] since the one before,
/// in stored units; `null` with fewer than two.
double? latestChange(Iterable<Measurement> measurements, MeasurementKind kind) {
  final history = historyOf(measurements, kind);
  if (history.length < 2) return null;
  return history.last.value - history[history.length - 2].value;
}
