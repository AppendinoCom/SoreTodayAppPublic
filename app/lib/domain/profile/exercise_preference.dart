/// What the lifter thinks of one exercise, for the smart workout.
enum ExercisePreference {
  /// Picked whenever it fits.
  favorite,

  /// Picked less often than it otherwise would be.
  less,

  /// Never recommended. The lifter can still add it by hand.
  never,
}

/// The lifter's preferences by exercise id.
///
/// Each one is stored as its own setting, [settingsPrefix] followed by the
/// exercise id, so two devices that mark different exercises never
/// overwrite each other's choice when they sync.
class ExercisePreferences {
  const ExercisePreferences([this._byExercise = const {}]);

  /// The preferences among all stored settings; other settings are ignored.
  factory ExercisePreferences.fromSettings(Map<String, Object?> settings) {
    final byExercise = <String, ExercisePreference>{};
    for (final MapEntry(:key, :value) in settings.entries) {
      if (!key.startsWith(settingsPrefix)) continue;
      final id = key.substring(settingsPrefix.length);
      final preference = parse(value);
      if (id.isNotEmpty && preference != null) byExercise[id] = preference;
    }
    return ExercisePreferences(byExercise);
  }

  static const settingsPrefix = 'exercisePreference.';

  /// The setting that holds the preference of [exerciseId].
  static String settingsKeyOf(String exerciseId) =>
      '$settingsPrefix$exerciseId';

  static ExercisePreference? parse(Object? value) {
    for (final preference in ExercisePreference.values) {
      if (preference.name == value) return preference;
    }
    return null;
  }

  final Map<String, ExercisePreference> _byExercise;

  ExercisePreference? of(String exerciseId) => _byExercise[exerciseId];

  bool isExcluded(String exerciseId) =>
      _byExercise[exerciseId] == ExercisePreference.never;

  /// The exercises marked [preference].
  Set<String> marked(ExercisePreference preference) => {
    for (final MapEntry(:key, :value) in _byExercise.entries)
      if (value == preference) key,
  };

  bool get isEmpty => _byExercise.isEmpty;

  /// With [exerciseId] marked [preference]; `null` clears its mark.
  ExercisePreferences withPreference(
    String exerciseId,
    ExercisePreference? preference,
  ) {
    final next = {..._byExercise};
    if (preference == null) {
      next.remove(exerciseId);
    } else {
      next[exerciseId] = preference;
    }
    return ExercisePreferences(next);
  }
}
