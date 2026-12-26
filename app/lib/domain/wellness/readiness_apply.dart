import '../model/planned_set.dart';
import '../model/routine.dart';
import '../model/slot.dart';
import '../week_planner/lighter_day.dart';
import 'lighter_session.dart';
import 'readiness.dart';
import 'readiness_cardio_apply.dart';
import 'readiness_rules.dart';
import 'workout_readiness.dart';

/// What applying the day's level does to one started workout
/// (docs/wellness/READINESS_PLAN.md §11.4.1, §11.8): the mark it carries,
/// the working sets taken out and the RIR it changes. Nothing else of the
/// plan changes; the weights are the tips' (rule 4a).
class ReadinessApplication {
  const ReadinessApplication({
    required this.mark,
    this.removals = const {},
    this.patches,
    this.plan,
  });

  final WorkoutReadiness mark;

  /// The working sets to take out of this workout, by slot id.
  final Map<String, ({String exerciseId, List<int> removed})> removals;

  /// A program day's slot patches with one more rep in reserve; `null`
  /// when they stay as they are.
  final Map<String, Map<String, Object?>>? patches;

  /// A free workout's plan with one more rep in reserve; `null` when it
  /// stays as it is.
  final Routine? plan;
}

/// [level] applied to a workout whose plan is [day]: for a program day the
/// day as the run plans it with the workout's [patches] laid over it; for
/// a free workout ([free]) the plan it carries.
///
/// `hold` changes no set: the mark alone holds the weights, and cardio
/// stays as planned. `lighter` takes the last working set off each lift
/// with [ReadinessRules.lighterFromSets] or more, gives one more rep in
/// reserve where a set has a target and eases the cardio (a slot logged
/// by distance, §11.5, `easedCardio`). With [cardioOnly] (the answer of
/// the cardio-only offer) only the cardio is eased: no lift is cut.
ReadinessApplication applyReadiness({
  required ReadinessEase level,
  required Routine day,
  required bool free,
  Map<String, Map<String, Object?>> patches = const {},
  ReadinessBand? band,
  int? score,
  bool cardioOnly = false,
}) {
  final bare = WorkoutReadiness(level: level, band: band, score: score);
  if (level != ReadinessEase.lighter) return ReadinessApplication(mark: bare);
  final lifts = cardioOnly
      ? const _Lifts()
      : _lighterLifts(day: day, free: free, patches: patches);
  // The lifts and the cardio are different slots: the cardio's patches
  // are laid over the lifts' and hold both.
  final cardio = easeCardio(
    day: lifts.plan ?? day,
    free: free,
    patches: lifts.patches ?? patches,
  );
  return ReadinessApplication(
    mark: bare.copyWith(
      removed: {
        for (final MapEntry(:key, :value) in lifts.removals.entries)
          key: value.removed,
      },
      patched: lifts.patched,
      cardio: cardio.before,
    ),
    removals: lifts.removals,
    patches: cardio.patches ?? lifts.patches,
    plan: cardio.plan ?? lifts.plan,
  );
}

/// What `lighter` does to the lifts of a workout.
class _Lifts {
  const _Lifts({
    this.removals = const {},
    this.patched = const [],
    this.patches,
    this.plan,
  });

  final Map<String, ({String exerciseId, List<int> removed})> removals;
  final List<String> patched;
  final Map<String, Map<String, Object?>>? patches;
  final Routine? plan;
}

_Lifts _lighterLifts({
  required Routine day,
  required bool free,
  required Map<String, Map<String, Object?>> patches,
}) {
  final lifts = day.copyWith(slots: [...day.slots.where(_isLift)]);
  final removals = lighterRemovals(
    lifts,
    const {},
    const Lighter.oneFewer(ReadinessRules.lighterFromSets),
  );
  final patched = <String>[];
  if (free) {
    final slots = [
      for (final slot in day.slots)
        _isLift(slot) ? withOneMoreInReserve(slot) : slot,
    ];
    for (final (index, slot) in slots.indexed) {
      if (!identical(slot, day.slots[index])) patched.add(slot.id);
    }
    return _Lifts(
      removals: removals,
      patched: patched,
      plan: patched.isEmpty ? null : day.copyWith(slots: slots),
    );
  }
  final newPatches = {...patches};
  for (final slot in day.slots.where(_isLift)) {
    final patch = oneMoreInReservePatch(slot, patches[slot.id]);
    if (patch == null) continue;
    newPatches[slot.id] = patch;
    patched.add(slot.id);
  }
  return _Lifts(
    removals: removals,
    patched: patched,
    patches: patched.isEmpty ? null : newPatches,
  );
}

bool _isLift(Slot slot) => !isCardioSlot(slot);

/// Whether [day] has a lift: a slot not logged by distance. A cardio-only
/// workout has no weights to keep.
bool hasLift(Routine day) => day.slots.any(_isLift);

/// What *Undo* after the start puts back (§11.3): the RIR of the slots
/// [mark] patched and the cardio it eased ([undoneCardio]), as a program
/// day's [patches] over [day] or a free workout's [day] itself.
({Map<String, Map<String, Object?>>? patches, Routine? plan}) undoneReadiness({
  required WorkoutReadiness mark,
  required Routine day,
  required bool free,
  Map<String, Map<String, Object?>> patches = const {},
}) {
  final rir = undoneRir(mark: mark, day: day, free: free, patches: patches);
  final cardio = undoneCardio(
    before: mark.cardio,
    day: rir.plan ?? day,
    free: free,
    patches: rir.patches ?? patches,
  );
  return (
    patches: cardio.patches ?? rir.patches,
    plan: cardio.plan ?? rir.plan,
  );
}

/// The RIR part of [undoneReadiness]: the RIR of the slots
/// [mark] patched, as a program day's [patches] over [day] or a free
/// workout's [day] itself.
({Map<String, Map<String, Object?>>? patches, Routine? plan}) undoneRir({
  required WorkoutReadiness mark,
  required Routine day,
  required bool free,
  Map<String, Map<String, Object?>> patches = const {},
}) {
  if (mark.patched.isEmpty) return (patches: null, plan: null);
  final ids = mark.patched.toSet();
  if (free) {
    return (
      patches: null,
      plan: day.copyWith(
        slots: [
          for (final slot in day.slots)
            ids.contains(slot.id) ? withOneLessInReserve(slot) : slot,
        ],
      ),
    );
  }
  final out = {...patches};
  for (final slot in day.slots) {
    if (!ids.contains(slot.id)) continue;
    final patch = oneLessInReservePatch(slot, patches[slot.id]);
    if (patch == null) {
      out.remove(slot.id);
    } else {
      out[slot.id] = patch;
    }
  }
  return (patches: out, plan: null);
}

/// The working sets taken out of a lift once *Undo* puts back the ones
/// the mark took ([ours]): what the lifter took out of [current] stays.
List<int> removedAfterUndo(List<int> current, List<int> ours) => [
  for (final index in current)
    if (!ours.contains(index)) index,
];

/// The working sets taken out of a lift once [ours] are taken out as
/// well: the lifter's own stay.
List<int> removedWith(List<int> current, List<int> ours) =>
    ({...current, ...ours}.toList()..sort());

/// The removed sets of a workout exercise by kind with its working ones
/// replaced by [working].
Map<SetType, List<int>> withWorkingRemoved(
  Map<SetType, List<int>> removed,
  List<int> working,
) =>
    {...removed, SetType.working: working}
      ..removeWhere((_, indexes) => indexes.isEmpty);
