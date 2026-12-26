import '../week_plan/calendar_day.dart';
import '../wellness/readiness_answer.dart';
import 'app_focus.dart';

/// *Apply changes* (`readinessApplies`, READINESS_PLAN.md §11.9).
enum ReadinessApplies {
  /// *Ask each day* (default).
  ask,

  /// *On its own*: applied when the day's first workout starts, at full
  /// confidence only.
  auto,
}

/// The Wellness settings (docs/WELLNESS.md §1.6, §5.3), stored with the
/// other preferences, each under its own key. Each gets its row in Profile
/// in the slice that gives it an effect.
class WellnessPrefs {
  const WellnessPrefs({
    this.enabled = false,
    this.dailyCheckIn = false,
    this.checkInShown = true,
    this.checkInSkipped = const {},
    this.guideSeen = false,
    this.sorenessOnToday = true,
    this.trainingLoadShown = true,
    this.muscleRecoveryShown = true,
    this.biomarkersShown = true,
    this.biologicalAgeShown = true,
    this.sleepShown = true,
    this.energyShown = true,
    this.tonightShown = true,
    this.activityShown = true,
    this.connectNotNow,
    this.scores = true,
    this.readinessOnToday = true,
    this.readinessAdjusts = true,
    this.sleepGoalMinutes = defaultSleepGoalMinutes,
    this.readinessApplies = ReadinessApplies.ask,
    this.planAnswers = const ReadinessAnswers(),
    this.focus = AppFocus.workouts,
    this.checkInReminder = false,
    this.checkInReminderMinutes = defaultCheckInReminderMinutes,
  });

  /// Reads stored settings; anything missing or out of range keeps its
  /// default.
  factory WellnessPrefs.fromMap(Map<String, Object?> map) {
    const defaults = WellnessPrefs();
    bool flag(String key, bool fallback) => map[key] as bool? ?? fallback;
    return WellnessPrefs(
      enabled: flag(keyEnabled, defaults.enabled),
      dailyCheckIn: flag(keyDailyCheckIn, defaults.dailyCheckIn),
      checkInShown: flag(keyCheckInShown, defaults.checkInShown),
      checkInSkipped: switch (map[keyCheckInSkipped]) {
        final List<Object?> days => {
          for (final day in days)
            if (day is String) day,
        },
        _ => defaults.checkInSkipped,
      },
      guideSeen: flag(keyGuideSeen, defaults.guideSeen),
      sorenessOnToday: flag(keySorenessOnToday, defaults.sorenessOnToday),
      trainingLoadShown: flag(keyTrainingLoadShown, defaults.trainingLoadShown),
      muscleRecoveryShown: flag(
        keyMuscleRecoveryShown,
        defaults.muscleRecoveryShown,
      ),
      biomarkersShown: flag(keyBiomarkersShown, defaults.biomarkersShown),
      biologicalAgeShown: flag(
        keyBiologicalAgeShown,
        defaults.biologicalAgeShown,
      ),
      sleepShown: flag(keySleepShown, defaults.sleepShown),
      energyShown: flag(keyEnergyShown, defaults.energyShown),
      tonightShown: flag(keyTonightShown, defaults.tonightShown),
      activityShown: flag(keyActivityShown, defaults.activityShown),
      connectNotNow: switch (map[keyConnectNotNow]) {
        final String day => CalendarDay.tryParse(day),
        _ => null,
      },
      scores: map[keyScores] as bool? ?? defaults.scores,
      readinessOnToday:
          map[keyReadinessOnToday] as bool? ?? defaults.readinessOnToday,
      readinessAdjusts:
          map[keyReadinessAdjusts] as bool? ?? defaults.readinessAdjusts,
      sleepGoalMinutes: switch (map[keySleepGoalMinutes]) {
        final int minutes
            when minutes >= minSleepGoalMinutes &&
                minutes <= maxSleepGoalMinutes =>
          minutes,
        _ => defaults.sleepGoalMinutes,
      },
      readinessApplies:
          ReadinessApplies.values
              .where((v) => v.name == map[keyReadinessApplies])
              .firstOrNull ??
          defaults.readinessApplies,
      // Until the one-time move has written them, the days of the old
      // list are read from it (`legacyKeyLowDayChoices`).
      planAnswers: ReadinessAnswers.fromSettings(
        map,
        legacy: map[legacyKeyLowDayChoices],
      ),
      focus: AppFocus.fromStored(map[AppFocus.key]),
      checkInReminder: flag(keyCheckInReminder, defaults.checkInReminder),
      checkInReminderMinutes: switch (map[keyCheckInReminderMinutes]) {
        final int minutes when minutes >= 0 && minutes < 24 * 60 => minutes,
        _ => defaults.checkInReminderMinutes,
      },
    );
  }

  static const keyEnabled = 'wellnessEnabled';
  static const keyDailyCheckIn = 'dailyCheckIn';
  static const keyCheckInShown = 'checkInShown';
  static const keyCheckInSkipped = 'checkInSkipped';
  static const keyGuideSeen = 'wellnessGuideSeen';

  /// The check-in reminder and its time: this phone's, like the workout
  /// reminder (`deviceOnlySettings`).
  static const keyCheckInReminder = 'checkInReminder';
  static const keyCheckInReminderMinutes = 'checkInReminderMinutes';

  /// The card switches the guide turns on with Wellness (§10.2).
  static const cardKeys = [
    keySorenessOnToday,
    keyTrainingLoadShown,
    keyMuscleRecoveryShown,
    keyBiomarkersShown,
    keyScores,
    keyReadinessOnToday,
    keyCheckInShown,
    keySleepShown,
    keyEnergyShown,
    keyBiologicalAgeShown,
    keyTonightShown,
    keyActivityShown,
  ];

  /// How many days *Not today* is remembered for.
  static const skippedDaysKept = 31;
  static const keySorenessOnToday = 'sorenessOnToday';
  static const keyTrainingLoadShown = 'trainingLoadShown';
  static const keyMuscleRecoveryShown = 'muscleRecoveryShown';
  static const keyBiomarkersShown = 'biomarkersShown';
  static const keyBiologicalAgeShown = 'biologicalAgeShown';
  static const keySleepShown = 'sleepShown';
  static const keyEnergyShown = 'energyShown';
  static const keyTonightShown = 'tonightShown';
  static const keyActivityShown = 'activityShown';
  static const keyConnectNotNow = 'todayConnectNotNow';
  static const keyScores = 'wellnessScores';
  static const keyReadinessOnToday = 'readinessOnToday';
  static const keyReadinessAdjusts = 'readinessAdjusts';
  static const keySleepGoalMinutes = 'sleepGoalMinutes';
  static const keyReadinessApplies = 'readinessApplies';

  /// The old list of Low-day choices, replaced by one row a day
  /// ([ReadinessAnswers]); read once and deleted.
  static const legacyKeyLowDayChoices = 'readinessChoices';

  static const defaultSleepGoalMinutes = 480;

  /// When the check-in reminder goes off by default: 8:00 (decision 1 of
  /// docs/APP_FOCUS.md).
  static const defaultCheckInReminderMinutes = 8 * 60;
  static const minSleepGoalMinutes = 360;
  static const maxSleepGoalMinutes = 600;

  /// The stored switch over all of Wellness, as Profile → Wellness edits
  /// it. Whether Wellness is on in effect is [active]: read that anywhere
  /// else. Off until the lifter turns it on.
  final bool enabled;

  /// The app focus (`AppFocus.key`), kept here so every read of [active]
  /// sees it; `AppPrefs.focus` gives it out.
  final AppFocus focus;

  /// Whether Wellness is on in effect: in Wellness focus always, else by
  /// [enabled] (docs/APP_FOCUS.md 1.1). Off: no card on Today, no
  /// Wellness tab, nothing read from the health store for wellness; what
  /// is stored stays.
  bool get active => isWellnessActive(focus: focus, wellnessEnabled: enabled);

  /// The morning check-in (part 6). Off until the lifter chooses it.
  final bool dailyCheckIn;

  /// The check-in reminder (docs/APP_FOCUS.md decision 1): one
  /// notification a day while the check-in is open. Off until chosen; it
  /// goes off only with [dailyCheckIn] on (`checkInReminderTimes`).
  final bool checkInReminder;

  /// When the check-in reminder goes off: minutes after midnight, local.
  final int checkInReminderMinutes;

  /// The answers of the check-in and the stress line on the Wellness tab.
  final bool checkInShown;

  /// The days (`2026-12-13`) whose check-in card the lifter put away with
  /// *Not today* or *Leave empty*.
  final Set<String> checkInSkipped;

  /// Whether the Wellness guide was offered and finished or put away: the
  /// *New: Wellness* card on Today shows until it is.
  final bool guideSeen;

  /// The soreness line on Today (§3.3).
  final bool sorenessOnToday;

  /// The Strain dial and the training load card of the Wellness tab.
  final bool trainingLoadShown;

  /// The muscle recovery card of the Wellness tab.
  final bool muscleRecoveryShown;

  /// The biomarker tiles of the Wellness tab.
  final bool biomarkersShown;

  /// The biological age card and page of the Wellness tab (part 9).
  final bool biologicalAgeShown;

  /// The Sleep card of the Wellness tab.
  final bool sleepShown;

  /// The Energy card of the Wellness tab (part 7).
  final bool energyShown;

  /// The Tonight card on Today, Wellness focus only (docs/APP_FOCUS.md
  /// decision 8).
  final bool tonightShown;

  /// The Activity today card on Today, Wellness focus only (decision 8).
  final bool activityShown;

  /// The day *Not now* put the connect card of Today away (3.4, T4);
  /// `null` when it never was.
  final CalendarDay? connectNotNow;

  /// Off: no Sleep or Readiness anywhere; Strain and load stay.
  final bool scores;

  /// The Readiness card on Today.
  final bool readinessOnToday;

  /// Off: Readiness lines only; no offer, nothing applied.
  final bool readinessAdjusts;

  /// *Apply changes*: ask each day, or apply on its own.
  final ReadinessApplies readinessApplies;

  /// The sleep the lifter aims for on an ordinary night.
  final int sleepGoalMinutes;

  /// The day's answers to the Readiness offer, one settings row a day
  /// (`readinessPlan.<day>`), the last [ReadinessAnswers.daysKept] days.
  final ReadinessAnswers planAnswers;

  Map<String, Object?> toMap() => {
    keyEnabled: enabled,
    keyDailyCheckIn: dailyCheckIn,
    keyCheckInShown: checkInShown,
    keyCheckInSkipped: [...checkInSkipped],
    keyGuideSeen: guideSeen,
    keySorenessOnToday: sorenessOnToday,
    keyTrainingLoadShown: trainingLoadShown,
    keyMuscleRecoveryShown: muscleRecoveryShown,
    keyBiomarkersShown: biomarkersShown,
    keyBiologicalAgeShown: biologicalAgeShown,
    keySleepShown: sleepShown,
    keyEnergyShown: energyShown,
    keyTonightShown: tonightShown,
    keyActivityShown: activityShown,
    keyConnectNotNow: connectNotNow?.toIso(),
    keyScores: scores,
    keyReadinessOnToday: readinessOnToday,
    keyReadinessAdjusts: readinessAdjusts,
    keySleepGoalMinutes: sleepGoalMinutes,
    keyReadinessApplies: readinessApplies.name,
    ...planAnswers.toSettings(),
    AppFocus.key: focus.name,
    keyCheckInReminder: checkInReminder,
    keyCheckInReminderMinutes: checkInReminderMinutes,
  };
}
