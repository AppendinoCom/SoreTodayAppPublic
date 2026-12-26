import 'package:intl/intl.dart';

import '../../domain/body/measurement.dart';
import '../../domain/settings/weight_unit.dart';
import '../../l10n/generated/app_localizations.dart';

/// The name of [kind] as the lifter reads it.
String measurementName(AppLocalizations l10n, MeasurementKind kind) =>
    switch (kind) {
      MeasurementKind.bodyFat => l10n.measureBodyFat,
      MeasurementKind.neck => l10n.measureNeck,
      MeasurementKind.shoulders => l10n.measureShoulders,
      MeasurementKind.chest => l10n.measureChest,
      MeasurementKind.waist => l10n.measureWaist,
      MeasurementKind.hips => l10n.measureHips,
      MeasurementKind.bicepsLeft => l10n.measureBicepsLeft,
      MeasurementKind.bicepsRight => l10n.measureBicepsRight,
      MeasurementKind.forearmLeft => l10n.measureForearmLeft,
      MeasurementKind.forearmRight => l10n.measureForearmRight,
      MeasurementKind.thighLeft => l10n.measureThighLeft,
      MeasurementKind.thighRight => l10n.measureThighRight,
      MeasurementKind.calfLeft => l10n.measureCalfLeft,
      MeasurementKind.calfRight => l10n.measureCalfRight,
    };

/// The unit [kind] is shown in: `cm`, `in` or `%`.
String measurementUnit(MeasurementKind kind, WeightUnit unit) => !kind.isLength
    ? '%'
    : LengthUnit.of(unit) == LengthUnit.cm
    ? 'cm'
    : 'in';

/// A stored value as the lifter reads it, without the unit: `84.5`.
String measurementNumber(
  AppLocalizations l10n,
  MeasurementKind kind,
  WeightUnit unit,
  double stored,
) =>
    NumberFormat('0.0', l10n.localeName).format(shownValue(kind, unit, stored));

/// A stored value with its unit: `84.5 cm`, `18.2 %`.
String measurementLabel(
  AppLocalizations l10n,
  MeasurementKind kind,
  WeightUnit unit,
  double stored,
) =>
    '${measurementNumber(l10n, kind, unit, stored)} '
    '${measurementUnit(kind, unit)}';

/// A change with its sign: `+0.5 cm`, `−1.0 %`, `±0 in`.
String measurementChangeLabel(
  AppLocalizations l10n,
  MeasurementKind kind,
  WeightUnit unit,
  double change,
) {
  final shown = shownValue(kind, unit, change.abs());
  final suffix = measurementUnit(kind, unit);
  if (shown < 0.05) return '±0 $suffix';
  final number = NumberFormat('0.0', l10n.localeName).format(shown);
  return '${change > 0 ? '+' : '−'}$number $suffix';
}
