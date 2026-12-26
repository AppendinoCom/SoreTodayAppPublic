import '../profile/training_profile.dart';

export '../profile/training_profile.dart' show ExperienceLevel, TrainingGoal;

/// Where the lifter trains; picks the equipment of their first gym.
enum TrainingPlace { commercialGym, homeGym, hotel, bodyweight }

/// Where the lifter's earlier training came from, as they said during
/// the first start.
enum HistorySource { imported, fresh }

/// How the lifter chose to begin, on the last step of the first start
/// ("How do you want to start?"), from the most guided to the least: a
/// ready-made program, a Smart workout made for each day, a routine of
/// their own, or an empty workout.
enum StartChoice { program, smart, routine, workout }

/// Whether Today's first card, before anything is trained, leads with
/// the Smart workout made for today: for a lifter who began with it and
/// wants the app to pick each day's session.
bool firstRunLeadsWithSmart(StartChoice? choice) => choice == StartChoice.smart;

/// The answers of the first start. Goal, experience and days a week are
/// fields of the training profile (the setting
/// [TrainingProfile.settingsKey]), the one place the Smart workout and the
/// cardio coach read them from; the rest of the first start's state is
/// kept under keys of its own. Any answer may be missing: every question
/// can be skipped, and only fields stored in the profile count as answered.
class OnboardingProfile {
  const OnboardingProfile({
    this.goal,
    this.experience,
    this.daysPerWeek,
    this.isCompleted = false,
    this.resumeStep,
    this.historySource,
    this.startChoice,
    this.isChecklistDismissed = false,
  });

  /// Reads stored answers; anything missing or unknown stays unanswered.
  factory OnboardingProfile.fromMap(Map<String, Object?> map) {
    final answers = _answersIn(map);
    return OnboardingProfile(
      goal: _named(TrainingGoal.values, answers[keyGoal]),
      experience: _named(ExperienceLevel.values, answers[keyExperience]),
      daysPerWeek: switch (answers[keyDaysPerWeek]) {
        final int days when days >= minDays && days <= maxDays => days,
        _ => null,
      },
      isCompleted: map[keyCompleted] == true,
      resumeStep: map[keyStep] is String ? map[keyStep]! as String : null,
      historySource: _named(HistorySource.values, map[keyHistory]),
      startChoice: _named(StartChoice.values, map[keyStart]),
      isChecklistDismissed: map[keyChecklistDismissed] == true,
    );
  }

  /// Answers kept as fields of the stored training profile.
  static const keyGoal = 'goal';
  static const keyExperience = 'level';
  static const keyDaysPerWeek = 'daysPerWeek';
  static const answerKeys = {keyGoal, keyExperience, keyDaysPerWeek};

  static const keyCompleted = 'onboarding.completed';
  static const keyStep = 'onboarding.step';
  static const keyHistory = 'onboarding.history';
  static const keyStart = 'onboarding.start';
  static const keyChecklistDismissed = 'onboarding.checklistDismissed';

  static const minDays = 1;
  static const maxDays = 7;

  final TrainingGoal? goal;
  final ExperienceLevel? experience;

  /// Training days a week the lifter means to keep, 1 to 7.
  final int? daysPerWeek;

  /// The first start is behind the lifter: finished or skipped.
  final bool isCompleted;

  /// The name of the step the lifter was on when they left the first
  /// start; it opens there again.
  final String? resumeStep;

  /// Whether the lifter brought their history along or starts fresh.
  final HistorySource? historySource;

  /// How the lifter chose to begin; `null` when the step was skipped.
  final StartChoice? startChoice;

  /// The lifter closed the "Get started" list on Today.
  final bool isChecklistDismissed;

  /// Every answer by its storage key; `null` means "not answered". The
  /// training profile's fields come as one map under its own key.
  Map<String, Object?> toMap() => {
    TrainingProfile.settingsKey: {
      if (goal != null) keyGoal: goal?.name,
      if (experience != null) keyExperience: experience?.name,
      if (daysPerWeek != null) keyDaysPerWeek: daysPerWeek,
    },
    keyCompleted: isCompleted ? true : null,
    keyStep: resumeStep,
    keyHistory: historySource?.name,
    keyStart: startChoice?.name,
    keyChecklistDismissed: isChecklistDismissed ? true : null,
  };

  /// A copy with the answers in [changes] (by storage key; the training
  /// profile's fields by [answerKeys]) replaced.
  OnboardingProfile withChanges(Map<String, Object?> changes) {
    final map = toMap();
    return OnboardingProfile.fromMap({
      ...map,
      ...{
        for (final change in changes.entries)
          if (!answerKeys.contains(change.key)) change.key: change.value,
      },
      TrainingProfile.settingsKey: withAnswers(
        map[TrainingProfile.settingsKey],
        changes,
      ),
    });
  }

  /// The stored training profile [stored] with the answers among
  /// [changes] put in (a `null` answer removed), its other fields kept.
  static Map<String, Object?> withAnswers(
    Object? stored,
    Map<String, Object?> changes,
  ) => {
    ..._profileJsonOf(stored),
    for (final change in changes.entries)
      if (answerKeys.contains(change.key)) change.key: change.value,
  }..removeWhere((key, value) => value == null);

  static Map<String, Object?> _answersIn(Map<String, Object?> map) =>
      _profileJsonOf(map[TrainingProfile.settingsKey]);

  static Map<String, Object?> _profileJsonOf(Object? stored) =>
      stored is Map ? stored.cast<String, Object?>() : const {};

  static T? _named<T extends Enum>(List<T> values, Object? name) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}
