import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../domain/cardio/cardio_modality.dart';
import '../../domain/cardio/cardio_session.dart';
import '../../domain/generator/workout_focus.dart';
import '../../domain/profile/training_profile.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../domain/week_planner/planned_session.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../common/formatting.dart';
import 'activity_text.dart';

/// What a planned item is called: the routine or program day by its name,
/// a Smart workout by its focus, cardio by its type and machine.
String plannedTitle(AppLocalizations l10n, PlannedSession session) =>
    switch (session.kind) {
      _ when session.activity != null => activityLabel(l10n, session),
      _ when session.isAfterLifting => l10n.wpPlusCardio(session.minutes ?? 0),
      PlannedKind.rest => l10n.wpRestDay,
      PlannedKind.strength => switch ((
        session.title,
        session.strength?.focus,
      )) {
        (final title?, _) => l10n.routineName(title),
        (_, final focus?) => l10n.wpSmartTitle(focusText(l10n, focus)),
        _ => l10n.wpSmartAny,
      },
      PlannedKind.cardio => switch (session.cardio) {
        final cardio? => l10n.wpCardioTitle(
          cardioTypeText(l10n, cardio.type),
          modalityText(l10n, cardio.modality),
        ),
        null => l10n.wpTotalsCardio,
      },
    };

/// `45 min · zone 2`, or what is known of it.
String plannedLine(AppLocalizations l10n, PlannedSession session) =>
    session.activity != null
    ? activityLine(l10n, session)
    : [
        if (session.minutes case final minutes? when minutes > 0)
          l10n.wpMinutes(minutes),
        if (session.cardio?.zone case final zone?) l10n.wpZone(zone),
      ].join(' · ');

String reasonText(AppLocalizations l10n, PlanReason reason) => switch (reason) {
  PlanReason.programSchedule => l10n.wpReasonProgramSchedule,
  PlanReason.programNext => l10n.wpReasonProgramNext,
  PlanReason.routinePlan => l10n.wpReasonRoutinePlan,
  PlanReason.splitRotation => l10n.wpReasonSplitRotation,
  PlanReason.easyWeek => l10n.wpReasonEasyWeek,
  PlanReason.zone2Base => l10n.wpReasonZone2Base,
  PlanReason.zone2Support => l10n.wpReasonZone2Support,
  PlanReason.hardSession => l10n.wpReasonHardSession,
  PlanReason.longSession => l10n.wpReasonLongSession,
  PlanReason.afterLifting => l10n.wpReasonAfterLifting,
  PlanReason.restAfterHard => l10n.wpReasonRestAfterHard,
  PlanReason.restBeforeHard => l10n.wpReasonRestBeforeHard,
  PlanReason.restDay => l10n.wpReasonRestDay,
  PlanReason.added => l10n.wpReasonAdded,
  PlanReason.yourPlan => l10n.wpReasonYourPlan,
};

IconData plannedIcon(PlannedSession session) => switch (session.kind) {
  PlannedKind.strength => Icons.fitness_center_rounded,
  PlannedKind.cardio => switch (session.cardio?.modality) {
    CardioModality.rowing => Icons.rowing_rounded,
    CardioModality.bike ||
    CardioModality.airBike ||
    CardioModality.outdoorCycle => Icons.pedal_bike_rounded,
    CardioModality.walk || CardioModality.hike => Icons.directions_walk_rounded,
    CardioModality.swim => Icons.pool_rounded,
    _ => Icons.directions_run_rounded,
  },
  PlannedKind.rest => Icons.bedtime_outlined,
};

String focusText(AppLocalizations l10n, WorkoutFocus focus) => switch (focus) {
  WorkoutFocus.auto => l10n.genFocusAuto,
  WorkoutFocus.fullBody => l10n.genFocusFullBody,
  WorkoutFocus.upper => l10n.genFocusUpper,
  WorkoutFocus.lower => l10n.genFocusLower,
  WorkoutFocus.push => l10n.genFocusPush,
  WorkoutFocus.pull => l10n.genFocusPull,
  WorkoutFocus.legs => l10n.genFocusLegs,
};

String cardioTypeText(AppLocalizations l10n, CardioSessionType type) =>
    switch (type) {
      CardioSessionType.easy => l10n.cardioTypeEasy,
      CardioSessionType.long => l10n.cardioTypeLong,
      CardioSessionType.tempo => l10n.cardioTypeTempo,
      CardioSessionType.intervals => l10n.cardioTypeIntervals,
      CardioSessionType.hills => l10n.cardioTypeHills,
      CardioSessionType.hiit => l10n.cardioTypeHiit,
      CardioSessionType.recoveryWalk => l10n.cardioTypeRecoveryWalk,
      CardioSessionType.runWalk => l10n.cardioTypeRunWalk,
    };

String modalityText(AppLocalizations l10n, CardioModality m) => switch (m) {
  CardioModality.outdoorRun => l10n.cardioModRun,
  CardioModality.treadmill => l10n.cardioModTreadmill,
  CardioModality.rowing => l10n.cardioModRowing,
  CardioModality.bike => l10n.cardioModBike,
  CardioModality.airBike => l10n.cardioModAirBike,
  CardioModality.elliptical => l10n.cardioModElliptical,
  CardioModality.stairClimber => l10n.cardioModStairs,
  CardioModality.skiErg => l10n.cardioModSkiErg,
  CardioModality.jumpRope => l10n.cardioModJumpRope,
  CardioModality.walk => l10n.cardioModWalk,
  CardioModality.swim => l10n.cardioModSwim,
  CardioModality.outdoorCycle => l10n.cardioModCycle,
  CardioModality.hike => l10n.cardioModHike,
  CardioModality.other => l10n.cardioModOther,
};

String goalText(AppLocalizations l10n, TrainingGoal goal) => switch (goal) {
  TrainingGoal.loseFat => l10n.profileGoalLoseFat,
  TrainingGoal.generalFitness => l10n.profileGoalGeneralFitness,
  TrainingGoal.buildMuscle => l10n.profileGoalBuildMuscle,
  TrainingGoal.getStronger => l10n.profileGoalGetStronger,
};

/// `Mon`.
String plannerWeekday(AppLocalizations l10n, CalendarDay day) =>
    DateFormat.E(l10n.localeName).format(day.at(12, 0));

/// `Wednesday 9 Dec`.
String dayLong(AppLocalizations l10n, CalendarDay day) =>
    weekdayFormat(l10n.localeName).format(day.at(12, 0));

/// `Wednesday`.
String plannerWeekdayLong(AppLocalizations l10n, CalendarDay day) =>
    DateFormat.EEEE(l10n.localeName).format(day.at(12, 0));
