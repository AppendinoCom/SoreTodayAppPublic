import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/wellness/sleep_score.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../wellness_text.dart';

/// The name of a Sleep band.
String sleepBandName(AppLocalizations l10n, SleepBand band) => switch (band) {
  SleepBand.great => l10n.slGreat,
  SleepBand.good => l10n.slGood,
  SleepBand.fair => l10n.slFair,
  SleepBand.poor => l10n.slPoor,
};

/// The name of a contributor of a measured night.
String sleepPartName(AppLocalizations l10n, SleepPart part) => switch (part) {
  SleepPart.timeAsleep => l10n.slTimeAsleep,
  SleepPart.efficiency => l10n.slEfficiency,
  SleepPart.continuity => l10n.slContinuity,
  SleepPart.deep => l10n.slDeepSleep,
  SleepPart.rem => l10n.slRemSleep,
  SleepPart.heartRateDip => l10n.slDip,
  SleepPart.bedtime => l10n.slBedtimeConsistency,
};

/// A weight in percent as the page writes it: `× 30%`, `× 12.5%`.
String weightText(AppLocalizations l10n, double percent) =>
    l10n.slWeight(NumberFormat('0.#', l10n.localeName).format(percent));

/// A part's share of the score with one or two decimals: `24.0`.
String shareText(AppLocalizations l10n, double value, {int decimals = 1}) =>
    NumberFormat(decimals == 1 ? '0.0' : '0.00', l10n.localeName).format(value);

/// Minutes as the Sleep page writes them: `7 h 12 min`, `45 min`.
String minutesText(AppLocalizations l10n, num minutes) =>
    durationText(l10n, minutes.round());

/// A clock time of minutes after midnight, as the phone shows it.
String minuteText(BuildContext context, int minutes) => timeOfDayText(
  context,
  TimeOfDay(hour: minutes ~/ 60 % 24, minute: minutes % 60),
);
