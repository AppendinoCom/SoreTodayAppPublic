import '../cardio/cardio_catalogue.dart';
import '../cardio/cardio_intensity.dart';
import '../cardio/cardio_segment.dart';
import '../model/exercise.dart';
import '../model/planned_set.dart';
import '../model/routine.dart';
import '../recovery/recovery.dart' show easySetRir;
import 'load_rules.dart';
import 'readiness.dart';
import 'readiness_rules.dart';
import 'training_load.dart';

/// The one line of advice on the Readiness card and under the dials
/// (docs/WELLNESS.md §3.4, docs/wellness/READINESS_PLAN.md §11.2), the
/// first that applies. Lines 1–6 say something unusual; 7–12 make sure an
/// ordinary day is never silent.
enum ReadinessLine {
  /// 1. Several signals are outside the normal range.
  bodySignalsOff,

  /// 2. Low with a hard session planned today.
  lowHardSession,

  /// 3. Low.
  low,

  /// 4. The training load is Overreaching.
  overreaching,

  /// 5. Sleep debt over two hours.
  sleepDebt,

  /// 6. High after two Moderate or Low days.
  bouncedBack,

  /// 7. Moderate in the hold zone (under `ReadinessPlanRules.holdBelow`).
  moderateHold,

  /// 8. Moderate with lifting planned.
  moderate,

  /// 9. Moderate with only cardio planned.
  moderateCardio,

  /// 10. Moderate with nothing planned.
  moderateFree,

  /// 11. High with something planned.
  high,

  /// 12. High with nothing planned, or a rest day.
  highFree,
}

/// The line for [readiness] with [hardSessionPlanned] today, whether
/// lifting or cardio is still planned, whether the score is in the
/// [holdZone], the training [load] status, the [sleepDebt] in minutes and
/// the bands of the days before, yesterday first (`null` for a day
/// without a score). There is a line whenever there is a Readiness.
ReadinessLine readinessLineOf({
  required Readiness readiness,
  required bool hardSessionPlanned,
  required bool liftingPlanned,
  required bool cardioPlanned,
  required bool holdZone,
  required LoadStatus? load,
  required double sleepDebt,
  required List<ReadinessBand?> before,
}) {
  final band = readiness.band;
  if (readiness.bodySignalsOff) return ReadinessLine.bodySignalsOff;
  if (band == ReadinessBand.low) {
    return hardSessionPlanned
        ? ReadinessLine.lowHardSession
        : ReadinessLine.low;
  }
  if (load == LoadStatus.overreaching) return ReadinessLine.overreaching;
  if (sleepDebt > ReadinessRules.sleepDebtLineMinutes) {
    return ReadinessLine.sleepDebt;
  }
  if (band == ReadinessBand.high &&
      before.length >= 2 &&
      before.take(2).every((b) => b != null && b != ReadinessBand.high)) {
    return ReadinessLine.bouncedBack;
  }
  final planned = liftingPlanned || cardioPlanned;
  if (band == ReadinessBand.high) {
    return planned ? ReadinessLine.high : ReadinessLine.highFree;
  }
  if (holdZone) return ReadinessLine.moderateHold;
  return liftingPlanned
      ? ReadinessLine.moderate
      : cardioPlanned
      ? ReadinessLine.moderateCardio
      : ReadinessLine.moderateFree;
}

/// *…and you are not recovering well* (§4.3): a Pushing or Overreaching
/// week with a mean Readiness under 50 over the last three days (the
/// days with a score; none without any).
bool notRecoveringWell(LoadStatus status, List<int?> lastThree) {
  if (status != LoadStatus.pushing && status != LoadStatus.overreaching) {
    return false;
  }
  final scores = lastThree.nonNulls.toList();
  if (scores.isEmpty) return false;
  final mean = scores.reduce((a, b) => a + b) / scores.length;
  return mean < ReadinessRules.recoveringBelow;
}

/// The Strain to aim for today (§4.2), from the Readiness band.
class StrainTarget {
  const StrainTarget(this.low, this.high);

  final double low;
  final double high;

  StrainPlacement place(double strain) => strain.round() > high
      ? StrainPlacement.above
      : strain.round() < low
      ? StrainPlacement.under
      : StrainPlacement.inRange;
}

enum StrainPlacement { under, inRange, above }

StrainTarget strainTargetOf(ReadinessBand band) => switch (band) {
  ReadinessBand.high => StrainTarget(
    ReadinessRules.highTarget.low,
    ReadinessRules.highTarget.high,
  ),
  ReadinessBand.moderate => StrainTarget(
    ReadinessRules.moderateTarget.low,
    ReadinessRules.moderateTarget.high,
  ),
  ReadinessBand.low => StrainTarget(
    ReadinessRules.lowTarget.low,
    ReadinessRules.lowTarget.high,
  ),
};

/// The load points [plan] would give (§4.2, "the plan's expected
/// Strain"), counted as a done workout is (§4.1): each working set of
/// lifting [hardSetPoints], one with a RIR target of [easySetRir] or more
/// [easySetPoints], warm-ups nothing; a cardio exercise its planned
/// minutes at the zone of its target effort, moderate without one.
double plannedLoadOf(Routine plan, Map<String, Exercise> exercises) {
  var points = 0.0;
  for (final slot in plan.slots) {
    final exercise = exercises[slot.exerciseId];
    if (exercise == null) continue;
    final cardio = modalityOfExercise(exercise) != null;
    for (final set in slot.sets) {
      if (cardio) {
        final minutes = (set.seconds ?? 0) / 60;
        final target = set.cardio;
        points +=
            minutes *
            (target == null
                ? CardioIntensity.ofZone(3).weight
                : CardioIntensity.ofZone(zoneOfEffort(target.effort)).weight);
        continue;
      }
      if (set.type == SetType.warmup) continue;
      final rir = set.rir;
      points += rir != null && rir >= easySetRir
          ? easySetPoints
          : hardSetPoints;
    }
  }
  return points;
}

/// Planned cardio of [minutes] without a known effort: moderate.
double plannedCardioLoad(int minutes) =>
    minutes * CardioIntensity.ofZone(3).weight;
