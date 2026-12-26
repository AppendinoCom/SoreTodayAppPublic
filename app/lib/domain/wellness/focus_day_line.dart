import '../settings/app_focus.dart';
import 'training_load.dart';
import 'readiness.dart';
import 'readiness_advice.dart';

/// The lines Wellness focus says about the day (docs/APP_FOCUS.md 3.3):
/// the unusual ones of the rules of docs/WELLNESS.md §3.4, in their order.
/// An ordinary day says nothing there, since no session is planned.
const wellnessFocusLines = {
  ReadinessLine.bodySignalsOff,
  ReadinessLine.low,
  ReadinessLine.overreaching,
  ReadinessLine.sleepDebt,
  ReadinessLine.bouncedBack,
};

/// The day's line of advice in [focus]: in Workouts focus the line of
/// [readinessLineOf] as Today has always shown it; in Wellness focus the
/// same rules with nothing planned, and only the lines of
/// [wellnessFocusLines] (`null` otherwise). Same rule order, one function;
/// only the wording forks, by the focus the screen shows.
ReadinessLine? focusDayLineOf({
  required AppFocus focus,
  required Readiness readiness,
  required bool hardSessionPlanned,
  required bool liftingPlanned,
  required bool cardioPlanned,
  required bool holdZone,
  required LoadStatus? load,
  required double sleepDebt,
  required List<ReadinessBand?> before,
}) {
  final wellness = focus == AppFocus.wellness;
  final line = readinessLineOf(
    readiness: readiness,
    // Wellness focus plans nothing (3.3).
    hardSessionPlanned: !wellness && hardSessionPlanned,
    liftingPlanned: !wellness && liftingPlanned,
    cardioPlanned: !wellness && cardioPlanned,
    holdZone: holdZone,
    load: load,
    sleepDebt: sleepDebt,
    before: before,
  );
  if (!wellness) return line;
  return wellnessFocusLines.contains(line) ? line : null;
}
