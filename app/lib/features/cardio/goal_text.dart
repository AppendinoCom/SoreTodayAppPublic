import '../../domain/cardio/cardio_modality.dart';
import '../../domain/cardio/session_goal.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/cardio_text.dart';
import 'cardio_labels.dart';

/// A distance of [modality] as the lifter reads it: metres for a rower,
/// ski erg or swim, else the lifter's [unit].
String goalDistance(
  AppLocalizations l10n,
  num meters,
  CardioModality modality,
  DistanceUnit unit,
) => countsInMetres(modality)
    ? l10n.unitMeters('${meters.round()}')
    : formatDistance(meters, unit, l10n.localeName);

/// A time goal: `10 min`, or `1:05:30` when not whole minutes.
String goalTime(AppLocalizations l10n, int seconds) => seconds % 60 == 0
    ? l10n.cardioMinutes(seconds ~/ 60)
    : formatStopwatch(seconds);

/// What [goal] is, `null` for no goal: `30 min`, `5 km`.
String? goalText(
  AppLocalizations l10n,
  SessionGoal goal,
  CardioModality modality,
  DistanceUnit unit,
) => switch (goal.kind) {
  SessionGoalKind.none => null,
  SessionGoalKind.time => goalTime(l10n, goal.value.round()),
  SessionGoalKind.distance => goalDistance(l10n, goal.value, modality, unit),
};

/// The name of a free session's workout: `Treadmill`, `Run outside · 5 km`.
String freeSessionName(
  AppLocalizations l10n,
  CardioModality modality,
  SessionGoal goal,
  DistanceUnit unit,
) {
  final activity = modalityLabel(l10n, modality);
  final text = goalText(l10n, goal, modality, unit);
  return text == null ? activity : l10n.cardioFreeName(activity, text);
}
