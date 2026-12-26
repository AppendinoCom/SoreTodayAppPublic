import 'package:material_ui/material_ui.dart';

import '../../../domain/wellness/readiness_advice.dart';
import '../../../domain/wellness/tonight.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../wellness_text.dart';

/// A clock time given as minutes after midnight, as the phone shows it:
/// `10:50 pm`.
String minuteClockText(BuildContext context, int minute) => timeOfDayText(
  context,
  TimeOfDay(hour: minute ~/ 60 % 24, minute: minute % 60),
);

/// The day's line in Wellness focus (docs/APP_FOCUS.md 3.3): new wording
/// for the same rules. The sleep debt names tonight's bedtime when there
/// is one. `null` for a line Wellness focus never says
/// (`focusDayLineOf`).
String? dayLineText(
  AppLocalizations l10n,
  ReadinessLine line,
  Tonight tonight,
  BuildContext context,
) {
  final bedtime = tonight.bedtimeMinute;
  return switch (line) {
    ReadinessLine.bodySignalsOff => l10n.wtLineBodySignals,
    ReadinessLine.low || ReadinessLine.lowHardSession => l10n.wtLineLow,
    ReadinessLine.overreaching => l10n.wtLineOverreaching,
    ReadinessLine.sleepDebt =>
      bedtime == null
          ? l10n.wtLineSleepDebtNoTime
          : l10n.wtLineSleepDebt(minuteClockText(context, bedtime)),
    ReadinessLine.bouncedBack => l10n.wtLineBouncedBack,
    _ => null,
  };
}
