import 'weight_unit.dart';

/// The unit a lifter sees distances in. Distances are always stored in
/// metres; this only changes what is shown and typed.
enum DistanceUnit {
  km(1000),
  mi(1609.344);

  const DistanceUnit(this.meters);

  /// Metres in one of this unit.
  final double meters;

  /// The unit that goes with a weight unit when the lifter has not picked
  /// one: miles with pounds, kilometres with kilograms.
  static DistanceUnit defaultFor(WeightUnit weight) =>
      weight == WeightUnit.lb ? mi : km;

  /// A stored distance in this unit.
  double fromMeters(num meters) => meters / this.meters;

  /// What the lifter typed, in metres to the centimetre.
  double toMeters(num shown) => (shown * meters * 100).roundToDouble() / 100;
}
