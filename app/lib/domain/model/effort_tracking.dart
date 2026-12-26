/// A program's or standalone routine's own choice about tracking effort
/// (reps in reserve, or RPE), over the app's setting. No choice (`null`)
/// follows the setting.
enum EffortTracking {
  on,
  off;

  static EffortTracking? fromJson(Object? name) => switch (name) {
    'on' => on,
    'off' => off,
    _ => null,
  };
}

/// Whether effort is tracked where the app's setting is [setting] and the
/// program or routine chose [own].
bool tracksEffort({required bool setting, EffortTracking? own}) =>
    switch (own) {
      EffortTracking.on => true,
      EffortTracking.off => false,
      null => setting,
    };
