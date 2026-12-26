import 'dart:math' as math;

import 'package:collection/collection.dart';

import '../stats/periods.dart';
import 'after_lifting.dart';
import 'cardio_context.dart';
import 'cardio_log.dart';
import 'cardio_modality.dart';
import 'cardio_paces.dart';
import 'cardio_prefs.dart';
import 'cardio_session.dart';
import 'modality_choice.dart';
import 'run_walk.dart';
import 'session_builder.dart';
import 'weekly_mix.dart';

export 'cardio_context.dart';

/// Why today's session is the one it is; the app words it.
enum SuggestionReason {
  hardDue,
  easyDue,

  /// A short easy block after today's lifting, no warm-up.
  afterLifting,

  /// The legs are still tired from lifting: easy, on a machine that
  /// spares them.
  legsTired,

  /// Yesterday was hard: easy today.
  afterHardDay,

  /// The week's cardio is done: something light, if anything.
  weekDone,

  /// The next step of the beginner's run/walk.
  runWalkStep,

  /// More after a hard or long session today: easy only.
  easyAfterToday,

  /// The day's Readiness answer is *Go lighter* (READINESS_PLAN.md §11.5):
  /// easy only.
  easyForReadiness,

  /// A key activity or a race on the legs is coming up: easy, on what
  /// spares them.
  beforeKey,

  /// The lifter's plan has this cardio today: it is theirs, not the
  /// app's pick.
  planned,
}

/// Today's suggested session with the week it belongs to.
class CardioSuggestion {
  const CardioSuggestion({
    required this.session,
    required this.reason,
    required this.progress,
    this.paces,
  });

  final CardioSession session;
  final SuggestionReason reason;
  final WeekProgress progress;

  /// The paces its targets came from; `null` when it goes by effort.
  final CardioPaces? paces;

  bool get isOptional => reason == SuggestionReason.weekDone;
}

/// Today's cardio for [context]: hard when one is due and neither the
/// legs nor yesterday stand in the way, then the long one, then easy.
/// Deterministic: the same context gives the same session. With
/// [easyOnly] (more after a hard or long session today) a hard or long
/// session gives way to a short easy one; [forReadiness] says the easy
/// day comes from the day's Readiness answer, not from today's training.
CardioSuggestion suggestCardio(
  CardioContext context, {
  CardioModality? on,
  bool easyOnly = false,
  bool forReadiness = false,
}) {
  final mix = weeklyMix(context.prefs, context.history, context.now);
  final progress = weekProgress(context.history, mix, context.now);
  final usual = _planToday(context, progress);
  final planned =
      easyOnly && (usual.type.isHard || usual.type == CardioSessionType.long)
      ? (
          type: CardioSessionType.easy,
          reason: forReadiness
              ? SuggestionReason.easyForReadiness
              : SuggestionReason.easyAfterToday,
          minutes: math.max(15, (context.prefs.minutes * 0.66).round()),
        )
      : usual;
  final plan = on == null
      ? planned
      : (
          type: typeFor(on, planned.type),
          reason: planned.reason,
          minutes: planned.minutes,
        );
  final modality =
      on ??
      chooseModality(plan.type, context, avoid: _yesterdayModality(context));
  final paces = pacesFor(
    modality,
    context.history.expand((a) => a.efforts),
    now: context.now,
  );
  final session = buildSession(
    plan.type,
    modality,
    minutes: plan.minutes,
    paces: paces,
    focus: context.prefs.focus,
    runWalkStage: _runWalkStage(context.history),
  );
  return CardioSuggestion(
    session: session,
    reason: plan.reason,
    progress: progress,
    paces: modality.paceStyle == PaceStyle.none ? null : paces,
  );
}

/// Today's block after lifting ([afterLiftingMinutes]) on the activity
/// the lifter set for it, else the machine that spares the legs most:
/// easy zone 2 with no warm-up. `null` when that kind is off or the
/// week's target is met.
CardioSuggestion? suggestAfterLifting(
  CardioContext context, {
  bool legDay = false,
}) {
  final prefs = context.prefs;
  final mix = weeklyMix(prefs, context.history, context.now);
  final progress = weekProgress(context.history, mix, context.now);
  final minutes = afterLiftingMinutes(
    prefs,
    minutesLeft: progress.minutesLeft,
    legDay: legDay,
  );
  if (minutes == null) return null;
  return CardioSuggestion(
    session: afterLiftingSession(
      afterLiftingModality(prefs, context.available),
      minutes,
    ),
    reason: SuggestionReason.afterLifting,
    progress: progress,
  );
}

/// The session [type] made fit for [modality] the lifter picked: itself
/// when it suits (`suitedTo`); a hard one it does not suit becomes
/// intervals, or easy when those do not suit either (no HIIT in the pool,
/// no intervals on a hike); anything else becomes easy.
CardioSessionType typeFor(CardioModality modality, CardioSessionType type) {
  if (suitedTo(type).contains(modality)) return type;
  const intervals = CardioSessionType.intervals;
  if (type.isHard && suitedTo(intervals).contains(modality)) return intervals;
  return CardioSessionType.easy;
}

typedef _Plan = ({
  CardioSessionType type,
  SuggestionReason reason,
  int minutes,
});

_Plan _planToday(CardioContext context, WeekProgress progress) {
  final prefs = context.prefs;
  final legs = context.legFreshness;
  final hardYesterday = _yesterday(context).any((a) => a.isHard);
  final short = math.max(15, (prefs.minutes * 0.66).round());
  if (legs < spentLegs) {
    return (
      type: CardioSessionType.recoveryWalk,
      reason: SuggestionReason.legsTired,
      minutes: short,
    );
  }
  if (context.legsNeededSoon) {
    return (
      type: CardioSessionType.easy,
      reason: SuggestionReason.beforeKey,
      minutes: short,
    );
  }
  if (prefs.focus == RunFocus.beginner) {
    final ranYesterday = _yesterday(context).any((a) => a.modality.isRunning);
    return ranYesterday || legs < tiredLegs
        ? (
            type: CardioSessionType.recoveryWalk,
            reason: SuggestionReason.afterHardDay,
            minutes: short,
          )
        : (
            type: CardioSessionType.runWalk,
            reason: SuggestionReason.runWalkStep,
            minutes: prefs.minutes,
          );
  }
  if (progress.isDone) {
    return (
      type: CardioSessionType.easy,
      reason: SuggestionReason.weekDone,
      minutes: short,
    );
  }
  final fresh = legs >= tiredLegs;
  if (progress.hardLeft > 0 && fresh && !hardYesterday) {
    return (
      type: _hardType(context),
      reason: SuggestionReason.hardDue,
      minutes: prefs.minutes,
    );
  }
  final easyMinutes = progress.mix.easyMinutes(prefs.minutes);
  final reason = !fresh
      ? SuggestionReason.legsTired
      : hardYesterday
      ? SuggestionReason.afterHardDay
      : SuggestionReason.easyDue;
  final minutes = easyMinutes == 0 ? prefs.minutes : easyMinutes;
  return (type: CardioSessionType.easy, reason: reason, minutes: minutes);
}

/// The hard session to do: lifting-first and fat-loss goals take short
/// machine HIIT; runners take turns between intervals and tempo, with
/// hills in every third hard session of a keep-fit week.
CardioSessionType _hardType(CardioContext context) {
  final prefs = context.prefs;
  final canRun = context.available.any((m) => m.isRunning);
  if (prefs.goal.isLiftingFirst ||
      (!canRun && prefs.goal == CardioGoal.loseFat)) {
    return CardioSessionType.hiit;
  }
  final hardDone = context.history.where((a) => a.isHard).length;
  if (prefs.focus == RunFocus.keepFit && hardDone % 3 == 2) {
    return CardioSessionType.hills;
  }
  return hardDone.isEven
      ? CardioSessionType.intervals
      : CardioSessionType.tempo;
}

Iterable<CardioActivity> _yesterday(CardioContext context) {
  final yesterday = dayOf(context.now).subtract(const Duration(days: 1));
  return context.history.where((a) => dayOf(a.at) == yesterday);
}

CardioModality? _yesterdayModality(CardioContext context) =>
    _yesterday(context).lastOrNull?.modality;

/// The beginner's run/walk stage: one stage for every two runs of at
/// least 20 minutes done, so each step is repeated once.
int _runWalkStage(List<CardioActivity> history) {
  final done = history
      .where((a) => a.modality.isRunning && a.seconds >= 1200)
      .length;
  return (done ~/ 2).clamp(0, lastRunWalkStage);
}
