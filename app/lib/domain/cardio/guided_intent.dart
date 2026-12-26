/// What a guided session is for: the lifter picks one and a duration, and
/// the app builds the session and says which range to stay in.
enum GuidedIntent {
  /// Steady zone 2: a larger share of the energy comes from fat.
  fatBurn(2, 2),

  /// Zone 2 to 3: long, even work for the aerobic base.
  endurance(2, 3),

  /// Zone 3 to 4: comfortably hard, sustained.
  tempo(3, 4),

  /// Zone 4 to 5 with easy recoveries between.
  intervals(4, 5);

  const GuidedIntent(this.zoneFrom, this.zoneTo);

  /// The zones of the main part.
  final int zoneFrom;
  final int zoneTo;

  static GuidedIntent? ofName(String? name) {
    for (final intent in values) {
      if (intent.name == name) return intent;
    }
    return null;
  }
}
