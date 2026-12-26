import 'package:material_ui/material_ui.dart';

import '../../domain/cardio/cardio_block.dart';
import '../../domain/cardio/cardio_modality.dart';
import '../../domain/cardio/guided_intent.dart';
import '../../domain/cardio/cardio_paces.dart';
import '../../domain/cardio/cardio_prefs.dart';
import '../../domain/cardio/cardio_segment.dart';
import '../../domain/cardio/cardio_session.dart';
import '../../domain/cardio/cardio_suggestion.dart';
import '../../domain/cardio/session_builder.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/cardio_text.dart';
import '../common/formatting.dart';
import '../common/proposal_day.dart' show importStoreName;
import '../../domain/today/today_training.dart';

String modalityLabel(AppLocalizations l10n, CardioModality m) => switch (m) {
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

IconData modalityIcon(CardioModality m) => switch (m) {
  CardioModality.outdoorRun => Icons.directions_run_rounded,
  CardioModality.treadmill => Icons.directions_run_rounded,
  CardioModality.rowing => Icons.rowing_rounded,
  CardioModality.bike || CardioModality.airBike => Icons.pedal_bike_rounded,
  CardioModality.elliptical => Icons.sync_alt_rounded,
  CardioModality.stairClimber => Icons.stairs_rounded,
  CardioModality.skiErg => Icons.downhill_skiing_rounded,
  CardioModality.jumpRope => Icons.cable_rounded,
  CardioModality.walk => Icons.directions_walk_rounded,
  CardioModality.swim => Icons.pool_rounded,
  CardioModality.outdoorCycle => Icons.directions_bike_rounded,
  CardioModality.hike => Icons.hiking_rounded,
  CardioModality.other => Icons.sports_rounded,
};

String sessionTypeLabel(AppLocalizations l10n, CardioSessionType t) =>
    switch (t) {
      CardioSessionType.easy => l10n.cardioTypeEasy,
      CardioSessionType.long => l10n.cardioTypeLong,
      CardioSessionType.tempo => l10n.cardioTypeTempo,
      CardioSessionType.intervals => l10n.cardioTypeIntervals,
      CardioSessionType.hills => l10n.cardioTypeHills,
      CardioSessionType.hiit => l10n.cardioTypeHiit,
      CardioSessionType.recoveryWalk => l10n.cardioTypeRecoveryWalk,
      CardioSessionType.runWalk => l10n.cardioTypeRunWalk,
    };

/// `Intervals · Rowing machine`.
String sessionTitle(AppLocalizations l10n, CardioSession session) =>
    l10n.cardioSessionTitle(
      sessionTypeLabel(l10n, session.type),
      modalityLabel(l10n, session.modality),
    );

/// What a segment is called; a run/walk calls its parts run and walk.
String segmentLabel(
  AppLocalizations l10n,
  SegmentKind kind, {
  bool isRunWalk = false,
}) => switch (kind) {
  SegmentKind.warmup => l10n.cardioSegWarmup,
  SegmentKind.steady => l10n.cardioSegSteady,
  SegmentKind.work => isRunWalk ? l10n.cardioSegRun : l10n.cardioSegWork,
  SegmentKind.recovery =>
    isRunWalk ? l10n.cardioSegWalk : l10n.cardioSegRecovery,
  SegmentKind.cooldown => l10n.cardioSegCooldown,
};

String reasonText(AppLocalizations l10n, SuggestionReason r) => switch (r) {
  SuggestionReason.hardDue => l10n.cardioWhyHard,
  SuggestionReason.afterLifting => l10n.cardioWhyAfterLifting,
  SuggestionReason.easyDue => l10n.cardioWhyEasy,
  SuggestionReason.legsTired => l10n.cardioWhyLegs,
  SuggestionReason.afterHardDay => l10n.cardioWhyAfterHard,
  SuggestionReason.weekDone => l10n.cardioWhyWeekDone,
  SuggestionReason.runWalkStep => l10n.cardioWhyRunWalk,
  SuggestionReason.easyAfterToday => l10n.cardioWhyEasyAfterToday,
  SuggestionReason.easyForReadiness => l10n.cardioWhyEasyForReadiness,
  SuggestionReason.beforeKey => l10n.cardioWhyBeforeKey,
  SuggestionReason.planned => l10n.cardioWhyPlanned,
};

String goalLabel(AppLocalizations l10n, CardioGoal g) => switch (g) {
  CardioGoal.loseFat => l10n.cardioGoalLoseFat,
  CardioGoal.generalFitness => l10n.cardioGoalFitness,
  CardioGoal.buildMuscle => l10n.cardioGoalMuscle,
  CardioGoal.getStronger => l10n.cardioGoalStrength,
};

String focusLabel(AppLocalizations l10n, RunFocus f) => switch (f) {
  RunFocus.keepFit => l10n.cardioFocusKeepFit,
  RunFocus.beginner => l10n.cardioFocusBeginner,
  RunFocus.fiveK => l10n.cardioFocus5k,
  RunFocus.tenK => l10n.cardioFocus10k,
};

/// A pace stored per kilometre as the modality reads it: per km or mile,
/// per 500 m, or as a speed.
String paceText(
  AppLocalizations l10n,
  double secondsPerKm,
  CardioModality modality,
  DistanceUnit unit,
) => switch (modality.paceStyle) {
  PaceStyle.per500m => l10n.cardioPace(
    formatStopwatch((secondsPerKm / 2).round()),
    l10n.unitMeters('500'),
  ),
  PaceStyle.per100m => l10n.cardioPace(
    formatStopwatch((secondsPerKm / 10).round()),
    l10n.unitMeters('100'),
  ),
  PaceStyle.speed => formatSpeed(
    l10n,
    unit.fromMeters(1000) / (secondsPerKm / 3600),
    unit,
  ),
  _ => formatPace(l10n, secondsPerKm * unit.meters / 1000, unit),
};

/// A target pace range: `5:10–5:40 /km`.
String paceRangeText(
  AppLocalizations l10n,
  CardioTarget target,
  CardioModality modality,
  DistanceUnit unit,
) {
  final from = paceText(l10n, target.paceFrom!, modality, unit);
  final to = paceText(l10n, target.paceTo!, modality, unit);
  // `5:10 /km` and `5:40 /km` share their unit: say it once.
  final space = to.indexOf(' ');
  final fromNumber = from.split(' ').first;
  return space < 0 ? '$from–$to' : '$fromNumber–$to';
}

/// How hard a segment is: `Effort 8/10 · Zone 4 · 4:40–4:50 /km · 6 %
/// incline`.
String targetText(
  AppLocalizations l10n,
  CardioTarget target,
  CardioModality modality,
  DistanceUnit unit,
) => [
  l10n.cardioEffort(target.effort),
  l10n.cardioZone(target.zone),
  if (target.hasPace) paceRangeText(l10n, target, modality, unit),
  if (target.incline != null)
    l10n.cardioIncline(formatNumber(target.incline!, l10n.localeName)),
].join(' · ');

/// How long a segment is: `1:00` or `400 m` / `0.25 mi`.
String segmentAmount(
  AppLocalizations l10n,
  CardioSegment segment,
  DistanceUnit unit,
) {
  final meters = segment.meters;
  if (meters != null) {
    return meters < 1000 && unit == DistanceUnit.km
        ? l10n.unitMeters('${meters.round()}')
        : formatDistance(meters, unit, l10n.localeName);
  }
  return formatStopwatch(segment.seconds ?? 0);
}

/// Where the paces of a suggestion on [modality] come from.
String pacesNote(
  AppLocalizations l10n,
  CardioPaces? paces,
  CardioModality modality,
) => paces == null
    ? l10n.cardioByEffort
    : paces.isOwn
    ? l10n.cardioPacesOwn
    : modality == CardioModality.swim
    ? l10n.cardioPacesDefaultSwim
    : l10n.cardioPacesDefault;

/// A cardio session done: `Run outside · 5.2 km · 31 min`.
String doneCardioWhat(
  AppLocalizations l10n,
  DoneCardio done,
  DistanceUnit unit,
) => [
  modalityLabel(l10n, done.modality),
  if (done.meters > 0 && done.modality.hasDistance)
    formatDistance(done.meters, unit, l10n.localeName),
  l10n.cardioMinutes(done.minutes),
].join(' \u00b7 ');

/// A cardio session done today, with where it came from when another
/// app recorded it: `Run outside · 5.2 km · 31 min today, from Apple
/// Health`.
String doneCardioLine(
  AppLocalizations l10n,
  DoneCardio done,
  DistanceUnit unit,
) {
  final what = doneCardioWhat(l10n, done, unit);
  return done.imported
      ? l10n.dtDoneLineFrom(what, importStoreName(l10n, done.importedFrom))
      : l10n.dtDoneLine(what);
}

/// What a guided session is for: `Fat burn`.
String intentLabel(AppLocalizations l10n, GuidedIntent intent) =>
    switch (intent) {
      GuidedIntent.fatBurn => l10n.cardioIntentFatBurn,
      GuidedIntent.endurance => l10n.cardioIntentEndurance,
      GuidedIntent.tempo => l10n.cardioIntentTempo,
      GuidedIntent.intervals => l10n.cardioIntentIntervals,
    };

/// Where a running session stands, as its blocks read: `Round 2 of 7`
/// inside an interval set, `Block 2 of 4` anywhere else.
String cardioPlaceText(
  AppLocalizations l10n,
  List<CardioSegment> segments,
  int index,
) {
  if (roundOf(segments, index) case final round?) {
    return l10n.cardioRoundOf(round.round, round.rounds);
  }
  final block = blockOf(segments, index);
  return block == null
      ? l10n.cardioSegmentOf(index + 1, segments.length)
      : l10n.cardioBlockOf(block.block, block.blocks);
}
