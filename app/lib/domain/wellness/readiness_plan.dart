import 'readiness.dart';
import 'readiness_confidence.dart';
import 'readiness_plan_rules.dart';

/// The day's level (docs/wellness/READINESS_PLAN.md §11.3): how much of
/// the plan Readiness suggests today. The steps of one scale.
enum ReadinessLevel {
  /// High, or Moderate from [ReadinessPlanRules.holdBelow]: nothing to ask.
  asPlanned,

  /// Moderate under [ReadinessPlanRules.holdBelow]: same weights as last
  /// time.
  hold,

  /// Low, or body signals off at any band: a lighter session.
  lighter,
}

/// The lifter's settings the day's offer reads.
class ReadinessPlanSettings {
  const ReadinessPlanSettings({
    required this.adjusts,
    this.applyOnItsOwn = false,
  });

  /// `wellnessEnabled`, `wellnessScores` and `readinessAdjusts` all on.
  final bool adjusts;

  /// *Apply changes: On its own* (`readinessApplies` = `auto`).
  final bool applyOnItsOwn;
}

/// What Readiness suggests for today and whether it asks.
class ReadinessPlan {
  const ReadinessPlan({
    required this.level,
    required this.confidence,
    this.restFirst = false,
    this.offered = false,
    this.appliesOnItsOwn = false,
  });

  static const none = ReadinessPlan(
    level: ReadinessLevel.asPlanned,
    confidence: ReadinessConfidence.noScore,
  );

  final ReadinessLevel level;
  final ReadinessConfidence confidence;

  /// *Rest today* comes first: Low two days running, or body signals off.
  final bool restFirst;

  /// The day's offer is due: a level to ask about, something planned,
  /// `readinessAdjusts` on, not answered and no workout started.
  final bool offered;

  /// The level is applied when the day's first workout starts, without
  /// asking: only at [ReadinessConfidence.full] and when chosen.
  final bool appliesOnItsOwn;
}

/// Whether [readiness] is in the *hold zone*: Moderate under
/// [ReadinessPlanRules.holdBelow].
bool inHoldZone(Readiness readiness) =>
    readiness.band == ReadinessBand.moderate &&
    readiness.score < ReadinessPlanRules.holdBelow;

/// Whether [readiness] is Low only because of the check-in's soreness
/// (§11.6 rule 4): worked out again with the soreness answer at
/// [ReadinessPlanRules.neutralSoreness] it would not be Low. The recovery
/// model already spares the sore muscles, so soreness is counted once.
bool lowFromSorenessAlone(Readiness readiness) {
  if (readiness.band != ReadinessBand.low) return false;
  final soreness = readiness.soreness;
  if (soreness == null || soreness <= ReadinessPlanRules.neutralSoreness) {
    return false;
  }
  final neutral = withSoreness(readiness, ReadinessPlanRules.neutralSoreness);
  return neutral.band != ReadinessBand.low;
}

/// The level of [readiness] alone, before what is planned and the
/// settings.
ReadinessLevel readinessLevelOf(Readiness readiness) {
  if (readiness.bodySignalsOff) return ReadinessLevel.lighter;
  if (readiness.band == ReadinessBand.low) {
    return lowFromSorenessAlone(readiness)
        ? ReadinessLevel.hold
        : ReadinessLevel.lighter;
  }
  return inHoldZone(readiness) ? ReadinessLevel.hold : ReadinessLevel.asPlanned;
}

/// Today's plan from [readiness] after [yesterday]'s band, with lifting
/// or cardio still planned, the lifter's [settings], whether the day was
/// already [answered] and whether a workout of today has [started].
ReadinessPlan readinessPlanOf({
  required Readiness? readiness,
  required ReadinessBand? yesterday,
  required bool liftingPlanned,
  required bool cardioPlanned,
  required ReadinessPlanSettings settings,
  bool answered = false,
  bool started = false,
}) {
  if (readiness == null) return ReadinessPlan.none;
  final confidence = readinessConfidenceOf(readiness);
  final level = readinessLevelOf(readiness);
  final restFirst =
      level == ReadinessLevel.lighter &&
      (readiness.bodySignalsOff || yesterday == ReadinessBand.low);
  final offered =
      level != ReadinessLevel.asPlanned &&
      settings.adjusts &&
      (liftingPlanned || cardioPlanned) &&
      !answered &&
      !started;
  return ReadinessPlan(
    level: level,
    confidence: confidence,
    restFirst: restFirst,
    offered: offered,
    appliesOnItsOwn:
        offered && settings.applyOnItsOwn && confidence.appliesOnItsOwn,
  );
}
