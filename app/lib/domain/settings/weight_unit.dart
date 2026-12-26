/// The unit a lifter sees weights in. Weights are always stored in
/// kilograms; this only changes what is shown and typed.
enum WeightUnit {
  kg(1, 2.5),
  lb(2.20462, 5);

  const WeightUnit(this._perKg, this.step);

  final double _perKg;

  /// The usual smallest jump on a bar, in this unit.
  final double step;

  /// A stored weight as the lifter sees it, to one decimal.
  double fromKg(num kilograms) =>
      this == kg ? kilograms.toDouble() : _round(kilograms * _perKg);

  /// What the lifter typed, as it is stored.
  double toKg(num shown) => this == kg ? shown.toDouble() : shown / _perKg;

  static double _round(double value) => (value * 10).round() / 10;
}
