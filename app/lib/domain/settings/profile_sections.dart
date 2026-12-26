import 'app_focus.dart';

/// The sections of the Profile tab, in their order on the page.
enum ProfileSection {
  account,
  appFocus,
  trainingProfile,
  gyms,
  reminders,
  wellness,

  /// Birth year, body weight and measurements: a section of its own only
  /// in Wellness focus, where Progress is hidden (5.2).
  body,
  data,
  heartRate,
  gps,
  appearance,
  units,
  timer,
  workout,
  plates,
  program,

  /// What only the hosted app has (`hosting/hosted_part.dart`); nothing in
  /// a copy without it.
  hosted,
  about,
}

/// The sections Wellness focus hides; their settings are kept (P6).
const _hiddenInWellness = {
  ProfileSection.trainingProfile,
  ProfileSection.gyms,
  ProfileSection.reminders,
  ProfileSection.heartRate,
  ProfileSection.gps,
  ProfileSection.timer,
  ProfileSection.workout,
  ProfileSection.plates,
  ProfileSection.program,
  ProfileSection.hosted,
};

/// The sections Profile shows in [focus] (docs/APP_FOCUS.md 5.2). The
/// check-in reminder gets its row with the reminder itself (slice 6).
List<ProfileSection> profileSections(AppFocus focus) => [
  for (final section in ProfileSection.values)
    if (switch (focus) {
      AppFocus.workouts => section != ProfileSection.body,
      AppFocus.wellness => !_hiddenInWellness.contains(section),
    })
      section,
];

/// What hides inside a section that stays (5.2), so a page reads only the
/// rule and never the focus itself.
extension FocusRows on AppFocus {
  /// Data: *Import from another app* brings workouts only.
  bool get showsForeignImport => this == AppFocus.workouts;

  /// Units: the weight step and the effort scale belong to the workout;
  /// in Wellness focus Units is weight and distance only.
  bool get showsWorkoutUnits => this == AppFocus.workouts;

  /// Profile → Wellness: the master switch, which in Wellness focus is the
  /// line *Wellness is this app's focus · Change* (1.1).
  bool get showsWellnessSwitch => this == AppFocus.workouts;

  /// Profile → Wellness: *Readiness adjusts suggestions* and *Apply
  /// changes*; without workouts there is nothing to adjust (part 7).
  bool get showsReadinessTraining => this == AppFocus.workouts;

  /// Profile → Wellness, *On Today*: the *Tonight* and *Activity today*
  /// switches, whose cards exist in Wellness focus only (decision 8).
  bool get showsTodayExtras => this == AppFocus.wellness;

  /// Profile → Wellness, *On Today*: *Readiness on Today*. In Wellness
  /// focus the Day hero is Today itself, so it always shows; only the
  /// scores switch hides its numbers.
  bool get showsReadinessOnToday => this == AppFocus.workouts;
}
