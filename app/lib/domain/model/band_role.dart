/// What a band does in an exercise.
enum BandRole {
  /// It helps: band-assisted pull-ups, chin-ups, dips. The load is the
  /// body less the band's pull, so a lighter band is harder, and no band
  /// is harder still.
  assistance,

  /// It is the load: band pull-aparts, band curls, banded push-ups. A
  /// stronger band is harder.
  resistance,

  /// It is added to a weight: banded squats and bench presses. Logged by
  /// the weight; the band is not picked per set (not supported yet).
  addedToWeight;

  /// The role [name] names, `null` for none or one this version does not
  /// know.
  static BandRole? fromJson(Object? name) =>
      name is String ? BandRole.values.asNameMap()[name] : null;

  /// Whether the band is picked per set in place of a weight.
  bool get isPicked => this != addedToWeight;
}
