/// What the lifter trains for. It decides reps, rest, sets and how much
/// weekly work each muscle gets.
enum TrainingGoal { loseFat, generalFitness, buildMuscle, getStronger }

/// How long the lifter has been training seriously.
enum ExperienceLevel { beginner, intermediate, advanced }

/// How a week of training is split into days.
enum SplitPreference {
  /// Chosen from the days per week: full body up to three days, upper and
  /// lower at four, push, pull and legs from five.
  auto,
  fullBody,
  upperLower,
  pushPullLegs,
}

/// How much the exercises change from one session to the next.
enum ExerciseVariety { low, medium, high }

/// What the lifter told the app about their training: the input of the
/// smart workout. Stored as one setting ([settingsKey]) and so synced like
/// every other setting.
class TrainingProfile {
  const TrainingProfile({
    this.goal = TrainingGoal.buildMuscle,
    this.level = ExperienceLevel.intermediate,
    this.daysPerWeek = 3,
    this.sessionMinutes = 60,
    this.split = SplitPreference.auto,
    this.prescribeRir = false,
    this.variety = ExerciseVariety.medium,
  });

  /// Reads a stored profile; anything missing or unknown keeps its default.
  factory TrainingProfile.fromJson(Object? json) {
    const defaults = TrainingProfile();
    if (json is! Map<String, Object?>) return defaults;
    return TrainingProfile(
      goal: _named(TrainingGoal.values, json['goal']) ?? defaults.goal,
      level: _named(ExperienceLevel.values, json['level']) ?? defaults.level,
      daysPerWeek: switch (json['daysPerWeek']) {
        final int days when days >= minDaysPerWeek && days <= maxDaysPerWeek =>
          days,
        _ => defaults.daysPerWeek,
      },
      sessionMinutes: switch (json['sessionMinutes']) {
        final int minutes when minutes >= 10 && minutes <= 240 => minutes,
        _ => defaults.sessionMinutes,
      },
      split: _named(SplitPreference.values, json['split']) ?? defaults.split,
      prescribeRir: json['prescribeRir'] as bool? ?? defaults.prescribeRir,
      variety:
          _named(ExerciseVariety.values, json['variety']) ?? defaults.variety,
    );
  }

  /// The setting the profile is stored under.
  static const settingsKey = 'trainingProfile';

  static const minDaysPerWeek = 1;
  static const maxDaysPerWeek = 7;

  final TrainingGoal goal;
  final ExperienceLevel level;
  final int daysPerWeek;

  /// How long a session usually is; the smart workout starts from it.
  final int sessionMinutes;
  final SplitPreference split;

  /// Whether working sets get a target RIR. Warm-ups never do.
  final bool prescribeRir;
  final ExerciseVariety variety;

  /// The split the lifter trains by: [split], or for [SplitPreference.auto]
  /// the one that fits [daysPerWeek].
  SplitPreference get resolvedSplit => switch (split) {
    SplitPreference.auto when daysPerWeek <= 3 => SplitPreference.fullBody,
    SplitPreference.auto when daysPerWeek == 4 => SplitPreference.upperLower,
    SplitPreference.auto => SplitPreference.pushPullLegs,
    _ => split,
  };

  TrainingProfile copyWith({
    TrainingGoal? goal,
    ExperienceLevel? level,
    int? daysPerWeek,
    int? sessionMinutes,
    SplitPreference? split,
    bool? prescribeRir,
    ExerciseVariety? variety,
  }) => TrainingProfile(
    goal: goal ?? this.goal,
    level: level ?? this.level,
    daysPerWeek: daysPerWeek ?? this.daysPerWeek,
    sessionMinutes: sessionMinutes ?? this.sessionMinutes,
    split: split ?? this.split,
    prescribeRir: prescribeRir ?? this.prescribeRir,
    variety: variety ?? this.variety,
  );

  Map<String, Object?> toJson() => {
    'goal': goal.name,
    'level': level.name,
    'daysPerWeek': daysPerWeek,
    'sessionMinutes': sessionMinutes,
    'split': split.name,
    'prescribeRir': prescribeRir,
    'variety': variety.name,
  };

  @override
  bool operator ==(Object other) =>
      other is TrainingProfile &&
      other.goal == goal &&
      other.level == level &&
      other.daysPerWeek == daysPerWeek &&
      other.sessionMinutes == sessionMinutes &&
      other.split == split &&
      other.prescribeRir == prescribeRir &&
      other.variety == variety;

  @override
  int get hashCode => Object.hash(
    goal,
    level,
    daysPerWeek,
    sessionMinutes,
    split,
    prescribeRir,
    variety,
  );
}

T? _named<T extends Enum>(List<T> values, Object? name) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  return null;
}
