import '../cardio/after_lifting.dart';
import '../cardio/cardio_intensity.dart';
import '../cardio/cardio_segment.dart';
import '../cardio/session_builder.dart';
import '../model/planned_set.dart';
import '../model/routine.dart';
import '../model/slot.dart';
import '../week_planner/planned_session.dart';
import 'eased_cardio.dart';
import 'readiness_apply.dart';
import 'readiness_cardio_apply.dart';
import 'workout_readiness.dart';

/// [plan] as the day's answer will make it once its workout starts
/// (docs/wellness/READINESS_PLAN.md §11.5, *the plan's expected Strain*):
/// on a `lighter` day the sets taken out are gone, the RIR is one more
/// where a target exists and the cardio is eased; with [cardioOnly] only
/// the cardio. Any other [ease] leaves it as it is (`hold` holds weights,
/// which the Strain does not count).
Routine planAsApplied(
  Routine plan,
  ReadinessEase ease, {
  bool cardioOnly = false,
}) {
  if (ease != ReadinessEase.lighter) return plan;
  final applied = applyReadiness(
    level: ease,
    day: plan,
    free: true,
    cardioOnly: cardioOnly,
  );
  final eased = applied.plan ?? plan;
  if (applied.removals.isEmpty) return eased;
  return eased.copyWith(
    slots: [
      for (final slot in eased.slots)
        switch (applied.removals[slot.id]) {
          null => slot,
          final cut => withSetGroups(
            slot,
            setGroups(
              Slot(
                id: slot.id,
                exerciseId: slot.exerciseId,
                sets: _withoutWorking(slot.sets, cut.removed),
              ),
            ),
          ),
        },
    ],
  );
}

/// [sets] without the working sets at [removed] (indexes among the
/// working sets).
List<PlannedSet> _withoutWorking(List<PlannedSet> sets, List<int> removed) {
  var working = -1;
  return [
    for (final set in sets)
      if (set.type != SetType.working || !removed.contains(++working)) set,
  ];
}

/// The load points of a week-plan cardio [item] of [minutes] on a
/// `lighter` day: the session the plan starts as (the blocks it was built
/// from, `buildSession`, or the block after lifting), eased (§11.5), each part at its zone. `null` when
/// it stays as planned (no item, a recovery walk, a run/walk step, a
/// session already short), so the caller counts it as planned.
double? easedCardioLoad(CardioItem? item, int minutes) {
  final eased = _easedItem(item, minutes);
  return eased == null ? null : segmentsLoad(eased);
}

/// The minutes of a week-plan cardio [item] of [minutes] on a `lighter`
/// day, as Today shows them once the day is answered; `null` when it stays
/// as planned.
int? easedCardioMinutes(CardioItem? item, int minutes) {
  final eased = _easedItem(item, minutes);
  if (eased == null) return null;
  return (eased.fold(0, (sum, s) => sum + s.estimatedSeconds()) / 60).round();
}

List<CardioSegment>? _easedItem(CardioItem? item, int minutes) {
  if (item == null || minutes <= 0) return null;
  final session =
      item.built ??
      (item.afterLifting
          ? afterLiftingSession(item.modality, minutes)
          : buildSession(item.type, item.modality, minutes: minutes));
  return easedCardio(session.segments);
}

/// Load points of [segments]: their minutes at the weight of their zone.
double segmentsLoad(List<CardioSegment> segments) => segments.fold(
  0,
  (sum, s) =>
      sum +
      s.estimatedSeconds() / 60 * CardioIntensity.ofZone(s.target.zone).weight,
);

/// Minutes of the block after lifting of [minutes] on a `lighter` day, at
/// zone 2; its load points.
double easedBlockLoad(int minutes) =>
    easedMainSeconds(main: minutes * 60) /
    60 *
    CardioIntensity.ofZone(2).weight;
