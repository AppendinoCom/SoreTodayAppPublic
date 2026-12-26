import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../domain/week_planner/activity_picks.dart';
import '../../domain/week_planner/planned_session.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../cardio/cardio.dart' show modalityIcon, modalityLabel;

String activityTypeText(AppLocalizations l10n, ActivityType type) =>
    switch (type) {
      ActivityType.run => l10n.paTypeRun,
      ActivityType.ride => l10n.paTypeRide,
      ActivityType.swim => l10n.paTypeSwim,
      ActivityType.hike => l10n.paTypeHike,
      ActivityType.sport => l10n.paTypeSport,
      ActivityType.strength => l10n.paTypeStrength,
      ActivityType.hardDay => l10n.paTypeHardDay,
      ActivityType.rest => l10n.paTypeRest,
    };

/// The picture of an activity type on its tile.
IconData activityTypeIcon(ActivityType type) => switch (type) {
  ActivityType.run => Icons.directions_run_rounded,
  ActivityType.ride => Icons.pedal_bike_rounded,
  ActivityType.swim => Icons.pool_rounded,
  ActivityType.hike => Icons.hiking_rounded,
  ActivityType.sport => Icons.sports_soccer_rounded,
  ActivityType.strength => Icons.fitness_center_rounded,
  ActivityType.hardDay => Icons.work_outline_rounded,
  ActivityType.rest => Icons.bedtime_outlined,
};

String effortText(AppLocalizations l10n, Effort effort) => switch (effort) {
  Effort.easy => l10n.paEasy,
  Effort.moderate => l10n.paModerate,
  Effort.hard => l10n.paHard,
};

/// What [pick] is called: `Rowing machine`, `Strength session`.
String pickText(AppLocalizations l10n, ActivityPick pick) =>
    switch (pick.modality) {
      final m? => modalityLabel(l10n, m),
      null => activityTypeText(l10n, pick.plannedType),
    };

/// The picture of [pick] in its row.
IconData pickIcon(ActivityPick pick) => switch (pick.modality) {
  final m? => modalityIcon(m),
  null => activityTypeIcon(pick.plannedType),
};

/// What an activity planned is called: its pick (`Rowing machine`,
/// `Run`), lifting of the lifter's own by its routine or Smart.
String activityWhat(AppLocalizations l10n, PlannedSession session) {
  final activity = session.activity!;
  if (session.title case final title?) {
    return l10n.routineName(title);
  }
  if (session.strength?.source == StrengthSource.smart) {
    return l10n.paLiftingSmart;
  }
  if (activity.modality case final m?) return modalityLabel(l10n, m);
  return activityTypeText(l10n, activity.type);
}

/// `Run · 10 km`, `Football · 90 min`, `Push day · 60 min`, `Rest day`.
String activityLabel(AppLocalizations l10n, PlannedSession session) {
  final activity = session.activity!;
  final what = activityWhat(l10n, session);
  if (activity.distanceKm case final km?) return l10n.paKm(what, _km(l10n, km));
  if (session.minutes case final minutes? when minutes > 0) {
    return l10n.paMin(what, minutes);
  }
  return what;
}

String importanceText(AppLocalizations l10n, ActivityImportance value) =>
    switch (value) {
      ActivityImportance.routine => l10n.paImportanceRoutine,
      ActivityImportance.key => l10n.paImportanceKey,
      ActivityImportance.race => l10n.paImportanceRace,
    };

String importanceHint(AppLocalizations l10n, ActivityImportance value) =>
    switch (value) {
      ActivityImportance.routine => l10n.paImportanceRoutineHint,
      ActivityImportance.key => l10n.paImportanceKeyHint,
      ActivityImportance.race => l10n.paImportanceRaceHint,
    };

/// `Hard`, or `Hard · 50 min` when the label has the distance; a key one
/// or a race says so first (`Key · Hard`), and a weekly one last
/// (`Easy · Weekly`).
String activityLine(AppLocalizations l10n, PlannedSession session) {
  final activity = session.activity!;
  if (activity.type == ActivityType.rest) return '';
  final effort = effortText(l10n, activity.effort);
  final minutes = session.minutes;
  var line = activity.distanceKm != null && minutes != null && minutes > 0
      ? l10n.paLine(effort, minutes)
      : effort;
  if (activity.importance != ActivityImportance.routine) {
    line = l10n.paImportanceLine(
      importanceText(l10n, activity.importance),
      line,
    );
  }
  if (session.seriesId != null) line = '$line · ${l10n.paWeekly}';
  return line;
}

String _km(AppLocalizations l10n, double km) =>
    NumberFormat('0.#', l10n.localeName).format(km);
