/// What the app is for (docs/APP_FOCUS.md part 1): training, optionally
/// with Wellness, or Wellness alone. It decides what the app shows, never
/// what it keeps: no record, sync collection, endpoint or MCP tool reads
/// it.
enum AppFocus {
  /// The app as it always was; Wellness on or off by its own switch.
  workouts,

  /// Wellness only: Wellness is always on and the workout surfaces hide.
  wellness;

  /// The settings key, synced with the other preferences (Decision 4).
  static const key = 'appFocus';

  /// Reads a stored focus; missing or unknown is [workouts], so nothing
  /// changes for anyone who installed before the focus existed (1.2).
  static AppFocus fromStored(Object? name) =>
      values.where((focus) => focus.name == name).firstOrNull ?? workouts;
}

/// Whether Wellness is on in effect: always in Wellness focus, else by its
/// own switch. The one rule every "is Wellness on" reads (1.1), so the two
/// preferences can never disagree on screen.
bool isWellnessActive({
  required AppFocus focus,
  required bool wellnessEnabled,
}) => focus == AppFocus.wellness || wellnessEnabled;

/// The tabs of the app, in the order of the router's branches.
enum AppTab { today, workouts, progress, wellness, profile }

/// The tabs the tab bar shows (1.1): Today, Workouts, Progress, Wellness
/// while it is on, and Profile; in Wellness focus Today, Wellness and
/// Profile.
List<AppTab> visibleTabs({
  required AppFocus focus,
  required bool wellnessEnabled,
}) => switch (focus) {
  AppFocus.wellness => const [AppTab.today, AppTab.wellness, AppTab.profile],
  AppFocus.workouts => [
    AppTab.today,
    AppTab.workouts,
    AppTab.progress,
    if (wellnessEnabled) AppTab.wellness,
    AppTab.profile,
  ],
};

/// Whether the workout reminders are scheduled: only while the lifter has
/// them on and the app is in Workouts focus. In Wellness focus their
/// settings are kept for the way back (part 6).
bool workoutRemindersScheduled({
  required AppFocus focus,
  required bool reminderOn,
}) => reminderOn && focus == AppFocus.workouts;

/// The tab to show when [current] may just have disappeared, after the
/// focus or the Wellness switch changed (here or on another device):
/// [current] while [visible] still has it, else Today.
AppTab landingTab(AppTab current, List<AppTab> visible) =>
    visible.contains(current) ? current : AppTab.today;

/// Whether connecting the health store asks to write workouts and body
/// weight too: not in Wellness focus, where they are asked for once, the
/// first time something is to be written (decision 7).
bool healthWritesAskedOnConnect(AppFocus focus) => focus == AppFocus.workouts;
