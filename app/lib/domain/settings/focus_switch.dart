import 'app_focus.dart';
import 'wellness_prefs.dart';

/// The three ways to use the app (docs/APP_FOCUS.md, *Names*), as the
/// *App focus* row of Profile names them.
enum FocusOutcome { workouts, workoutsAndWellness, wellness }

/// The outcome the two preferences give.
FocusOutcome focusOutcome({
  required AppFocus focus,
  required bool wellnessEnabled,
}) => switch (focus) {
  AppFocus.wellness => FocusOutcome.wellness,
  AppFocus.workouts when wellnessEnabled => FocusOutcome.workoutsAndWellness,
  AppFocus.workouts => FocusOutcome.workouts,
};

/// What the focus sheet holds (P2): the focus picked and, under Workouts,
/// the Wellness switch (*Also track sleep and recovery*, or *Keep the
/// Wellness tab* on the way back from Wellness focus).
class FocusChoice {
  const FocusChoice(this.focus, {required this.wellness});

  /// The choice the app is in now. From Wellness focus the switch under
  /// Workouts starts on, so going back keeps the tab (P4).
  factory FocusChoice.current({
    required AppFocus focus,
    required bool wellnessEnabled,
  }) => FocusChoice(
    focus,
    wellness: isWellnessActive(focus: focus, wellnessEnabled: wellnessEnabled),
  );

  final AppFocus focus;

  /// The switch under Workouts; kept while Wellness is picked, so the
  /// card shows it as it was when the lifter comes back to it.
  final bool wellness;

  /// Whether Wellness is on once this choice is made: always in Wellness
  /// focus (1.1), else by the switch.
  bool get keepsWellness =>
      isWellnessActive(focus: focus, wellnessEnabled: wellness);

  FocusChoice copyWith({AppFocus? focus, bool? wellness}) =>
      FocusChoice(focus ?? this.focus, wellness: wellness ?? this.wellness);

  /// Whether making this choice would change anything from [from]: the
  /// sheet's *Switch* is active only then.
  bool differsFrom(FocusChoice from) =>
      focus != from.focus || keepsWellness != from.keepsWellness;

  @override
  bool operator ==(Object other) =>
      other is FocusChoice &&
      other.focus == focus &&
      other.wellness == wellness;

  @override
  int get hashCode => Object.hash(focus, wellness);

  @override
  String toString() => 'FocusChoice($focus, wellness: $wellness)';
}

/// What *Switch* on the focus sheet does next (5.3).
enum FocusSwitchStep {
  /// Nothing changed: *Switch* is not active.
  unchanged,

  /// Into Wellness focus while a workout is in progress: refused (P5).
  refused,

  /// Into Wellness focus: ask first, two tabs disappear (P3).
  confirm,

  /// Anything else hides nothing that cannot be seen again: no dialog (P4).
  apply,
}

/// The step *Switch* takes from [from] to [to].
FocusSwitchStep focusSwitchStep({
  required FocusChoice from,
  required FocusChoice to,
  required bool workoutInProgress,
}) {
  if (!to.differsFrom(from)) return FocusSwitchStep.unchanged;
  final intoWellness =
      to.focus == AppFocus.wellness && from.focus != AppFocus.wellness;
  if (!intoWellness) return FocusSwitchStep.apply;
  return workoutInProgress ? FocusSwitchStep.refused : FocusSwitchStep.confirm;
}

/// The preferences a switch to [to] writes: the focus, and Wellness on in
/// Wellness focus (1.1) or as the switch under Workouts says. Nothing
/// else changes; no data is touched.
Map<String, Object?> focusSwitchWrites(FocusChoice to) => {
  AppFocus.key: to.focus.name,
  WellnessPrefs.keyEnabled: to.keepsWellness,
};

/// Whether the switch from [from] to [to] turns Wellness on, so its stored
/// days catch up at once, as the master switch does.
bool focusSwitchTurnsWellnessOn(FocusChoice from, FocusChoice to) =>
    !from.keepsWellness && to.keepsWellness;
