import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/wellness/training_load.dart';
import '../../l10n/generated/app_localizations.dart';

/// `7 h 12 min`; `45 min` under an hour.
String durationText(AppLocalizations l10n, int minutes) {
  if (minutes < 60) return l10n.wlMinutes(minutes);
  return l10n.wlDuration(
    minutes ~/ 60,
    (minutes % 60).toString().padLeft(2, '0'),
  );
}

/// A sleep goal: `8 h`, `7 h 30`.
String goalText(AppLocalizations l10n, int minutes) => minutes % 60 == 0
    ? l10n.wlHours(minutes ~/ 60)
    : l10n.wlHoursMinutes(minutes ~/ 60, '${minutes % 60}');

/// A clock time as the phone shows it, after its 12/24-hour setting:
/// `11:24 pm` or `23:24`.
String timeOfDayText(BuildContext context, TimeOfDay time) =>
    MaterialLocalizations.of(context)
        .formatTimeOfDay(
          time,
          alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
        )
        .toLowerCase();

/// The clock time of [moment] as the phone shows it, as [timeOfDayText].
String clockText(BuildContext context, DateTime moment) =>
    timeOfDayText(context, TimeOfDay.fromDateTime(moment.toLocal()));

/// A number of load points, whole.
int points(double value) => value.round();

/// The ratio against the usual week, `1.24`.
String ratioText(AppLocalizations l10n, double ratio) =>
    NumberFormat('0.00', l10n.localeName).format(ratio);

/// The name of a training load status.
String loadStatusName(AppLocalizations l10n, LoadStatus status) =>
    switch (status) {
      LoadStatus.calibrating => l10n.wlStatusCalibrating,
      LoadStatus.below => l10n.wlStatusBelow,
      LoadStatus.steady => l10n.wlStatusSteady,
      LoadStatus.building => l10n.wlStatusBuilding,
      LoadStatus.pushing => l10n.wlStatusPushing,
      LoadStatus.overreaching => l10n.wlStatusOverreaching,
    };

/// The one line that says what a status means (§4.3).
String loadStatusLine(
  AppLocalizations l10n,
  LoadStatus status, {
  bool notRecovering = false,
}) => switch (status) {
  LoadStatus.calibrating => l10n.wlLineCalibrating,
  LoadStatus.below => l10n.wlLineBelow,
  LoadStatus.steady => l10n.wlLineSteady,
  LoadStatus.building => l10n.wlLineBuilding,
  LoadStatus.pushing =>
    notRecovering ? l10n.rdLinePushingNotRecovering : l10n.wlLinePushing,
  LoadStatus.overreaching =>
    notRecovering
        ? l10n.rdLineOverreachingNotRecovering
        : l10n.wlLineOverreaching,
};
