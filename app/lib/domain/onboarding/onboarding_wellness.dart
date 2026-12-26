import '../settings/focus_switch.dart';
import '../settings/wellness_prefs.dart';

/// What answering the focus question (O2) writes: the focus and the
/// Wellness switch, by the same rule as the focus sheet in Profile, and
/// the Wellness guide marked seen, so the *New: Wellness* card on Today
/// never shows to someone who just answered (docs/APP_FOCUS.md 2.3).
Map<String, Object?> focusAnswerWrites(FocusChoice choice) => {
  ...focusSwitchWrites(choice),
  WellnessPrefs.keyGuideSeen: true,
};

/// Whether the morning check-in (O5) is on unless the lifter says
/// otherwise: in Wellness focus without a health source it is how the app
/// learns about the night (2.3); otherwise it is offered, off.
bool checkInOnByDefault({
  required FocusOutcome outcome,
  required bool connected,
}) => outcome == FocusOutcome.wellness && !connected;

/// The steps of the sleep goal (O6), in minutes.
const sleepGoalStepMinutes = 15;

/// The sleep goal one step up or down from [minutes], kept within 6 to
/// 10 hours.
int steppedSleepGoal(int minutes, {required bool up}) =>
    (minutes + (up ? sleepGoalStepMinutes : -sleepGoalStepMinutes)).clamp(
      WellnessPrefs.minSleepGoalMinutes,
      WellnessPrefs.maxSleepGoalMinutes,
    );

/// Where the sleep and heart data stand on the closing page (O7).
enum HealthReadState {
  /// No health store connected.
  notConnected,

  /// Connected; the last 90 days are being read back.
  reading,

  /// Connected and read back.
  read,
}

/// The state of the health read for O7.
HealthReadState healthReadState({
  required bool connected,
  required bool backfilled,
}) {
  if (!connected) return HealthReadState.notConnected;
  return backfilled ? HealthReadState.read : HealthReadState.reading;
}
