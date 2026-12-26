import 'dart:math' as math;

import '../cardio/after_lifting.dart';
import '../cardio/cardio_context.dart';
import '../cardio/cardio_log.dart';
import '../cardio/cardio_modality.dart';
import '../cardio/cardio_prefs.dart';
import '../cardio/cardio_session.dart';
import '../cardio/modality_choice.dart';
import '../cardio/session_builder.dart';
import '../cardio/weekly_mix.dart';
import '../model/week_kind.dart';
import 'plan_reason.dart';

/// One cardio session the week still needs, before it has a day.
class CardioNeed {
  const CardioNeed({
    required this.type,
    required this.minutes,
    required this.modality,
    required this.zone,
    required this.reason,
    this.inGym,
    this.afterLifting = false,
  });

  final CardioSessionType type;
  final int minutes;

  /// What to do it on, on a day of its own.
  final CardioModality modality;

  /// The gym machine to do it on instead, on a day the lifter is in the
  /// gym to lift anyway (`gymMachineFor`); `null` keeps [modality].
  final CardioModality? inGym;

  /// The heart-rate zone most of it is done in.
  final int zone;
  final PlanReason reason;

  /// A block right after the lifting of its day, not a session of its
  /// own.
  final bool afterLifting;

  bool get isHard => type.isHard;

  CardioNeed copyWith({int? minutes}) => CardioNeed(
    type: type,
    minutes: minutes ?? this.minutes,
    modality: modality,
    inGym: inGym,
    zone: zone,
    reason: reason,
    afterLifting: afterLifting,
  );
}

/// The cardio the rest of the week still needs, in minutes, and what it
/// is made of: blocks after lifting ([afterLifting]) and sessions of
/// their own ([easy], [hard]). The planner hands it out ([planWeek]):
/// the lifter's own planned cardio first, then a block on each lifting
/// day, then sessions of their own on days without lifting.
class CardioBudget {
  const CardioBudget({
    required this.minutesLeft,
    this.afterLifting,
    this.easy,
    this.hard,
    this.hardCount = 0,
  });

  /// Nothing to plan.
  static const none = CardioBudget(minutesLeft: 0);

  /// The target less what this week already did.
  final int minutesLeft;

  /// A block after lifting at its usual length; `null` when off.
  final CardioNeed? afterLifting;

  /// An easy session of its own at its usual length; `null` when off.
  final CardioNeed? easy;

  /// A hard session of its own; `null` when the week has none.
  final CardioNeed? hard;

  /// Hard sessions of their own the week still has.
  final int hardCount;
}

/// The cardio a goal asks for when the lifter never set any.
CardioPrefs defaultCardioPrefs(TrainingGoal goal) =>
    CardioPrefs.defaultFor(goal);

/// Most minutes of an easy session for a lifting-first goal.
const liftingFirstEasyMinutes = 45;

/// Most minutes of a HIIT session.
const hiitMinutes = 25;

/// The heart-rate zone [type] is mostly done in.
int zoneOf(CardioSessionType type) => switch (type) {
  CardioSessionType.recoveryWalk => 1,
  CardioSessionType.easy ||
  CardioSessionType.long ||
  CardioSessionType.runWalk => 2,
  CardioSessionType.tempo => 3,
  CardioSessionType.intervals ||
  CardioSessionType.hills ||
  CardioSessionType.hiit => 4,
};

/// The week's cardio target of [prefs] in a week of [weekKind]: a
/// quarter less in a deload week; `null` when no cardio is planned.
int? weekCardioTarget(CardioPrefs prefs, WeekKind weekKind) {
  if (!prefs.plansCardio) return null;
  final shorter = weekKind == WeekKind.deload ? 0.75 : 1.0;
  return (prefs.weeklyMinutes * shorter).round();
}

/// What is left of the week's cardio target of [prefs] after [history]
/// on [now], and what to fill it with. A deload week of the program
/// ([weekKind]) has a quarter less; an intro or deload week, and
/// lifting-first goals, have no hard sessions. Nothing when [prefs]
/// plan no cardio.
CardioBudget cardioBudget({
  required CardioPrefs prefs,
  required List<CardioActivity> history,
  required DateTime now,
  required Set<CardioModality> available,
  WeekKind weekKind = WeekKind.normal,
}) {
  if (!prefs.plansCardio) return CardioBudget.none;
  final mix = weeklyMix(prefs, history, now);
  final progress = weekProgress(history, mix, now);
  final target = weekCardioTarget(prefs, weekKind) ?? 0;
  final easyWeek = weekKind != WeekKind.normal;
  final context = CardioContext(
    now: now,
    available: available,
    prefs: prefs,
    history: history,
  );
  final hardDone = history.where((a) => a.isHard).length;
  final length = prefs.goal.isLiftingFirst
      ? math.min(prefs.standalone.minutes, liftingFirstEasyMinutes)
      : prefs.standalone.minutes;
  final hardCount = prefs.goal.isLiftingFirst || easyWeek
      ? 0
      : progress.hardLeft;
  return CardioBudget(
    minutesLeft: math.max(0, target - progress.minutesDone),
    afterLifting: prefs.afterLifting.on
        ? _afterLifting(prefs, available)
        : null,
    easy: prefs.standalone.on
        ? _need(
            context,
            CardioSessionType.easy,
            length,
            easyWeek
                ? PlanReason.easyWeek
                : prefs.goal.isLiftingFirst
                ? PlanReason.zone2Support
                : PlanReason.zone2Base,
          )
        : null,
    hard: prefs.standalone.on && hardCount > 0
        ? _hard(prefs, context, hardDone)
        : null,
    hardCount: prefs.standalone.on ? hardCount : 0,
  );
}

CardioNeed _need(
  CardioContext context,
  CardioSessionType type,
  int minutes,
  PlanReason reason,
) {
  final preferred = context.prefs.preferredAmong(
    context.prefs.standalone,
    context.available,
  );
  final modality = preferred != null && suitedTo(type).contains(preferred)
      ? preferred
      : chooseModality(type, context);
  return CardioNeed(
    type: type,
    minutes: minutes,
    modality: modality,
    inGym: gymMachineFor(type, context, modality),
    zone: zoneOf(type),
    reason: reason,
  );
}

/// The block after lifting: easy zone 2 on the preferred activity when
/// the gym has it, else on the machine that spares the legs most.
CardioNeed _afterLifting(CardioPrefs prefs, Set<CardioModality> available) =>
    CardioNeed(
      type: CardioSessionType.easy,
      minutes: prefs.afterLifting.minutes,
      modality: afterLiftingModality(prefs, available),
      zone: 2,
      reason: PlanReason.afterLifting,
      afterLifting: true,
    );

/// A hard session: short machine HIIT for fat loss without running,
/// otherwise intervals and tempo in turn, by how many hard sessions came
/// before.
CardioNeed _hard(CardioPrefs prefs, CardioContext context, int hardBefore) {
  final canRun = context.available.any((m) => m.isRunning);
  if (!canRun || prefs.focus == RunFocus.beginner) {
    return _need(
      context,
      CardioSessionType.hiit,
      math.min(prefs.standalone.minutes, hiitMinutes),
      PlanReason.hardSession,
    );
  }
  final type = hardBefore.isEven
      ? CardioSessionType.intervals
      : CardioSessionType.tempo;
  return _need(context, type, prefs.standalone.minutes, PlanReason.hardSession);
}

/// The gym machine a [type] session chosen on [chosen] moves to on a day
/// with lifting: the lifter is at the gym anyway, so a run outside
/// becomes the treadmill, a ride outside the bike. `null` when [chosen]
/// is a machine already, when it is the lifter's favourite (the profile
/// asks for it), or when the gym has no machine that suits [type].
CardioModality? gymMachineFor(
  CardioSessionType type,
  CardioContext context,
  CardioModality chosen,
) {
  if (!chosen.isOutdoors && !chosen.isOuting) return null;
  if (context.prefs.favourite == chosen) return null;
  final machines = {
    for (final m in context.available)
      if (!m.isOutdoors && !m.isOuting) m,
  };
  final suited = suitedTo(type).where(machines.contains);
  if (suited.isEmpty) return null;
  final choice = chooseModality(
    type,
    CardioContext(
      now: context.now,
      available: suited.toSet(),
      prefs: context.prefs,
      history: context.history,
      legFreshness: context.legFreshness,
    ),
  );
  return suited.contains(choice) ? choice : suited.first;
}
