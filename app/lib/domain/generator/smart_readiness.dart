import 'dart:math' as math;

import '../model/planned_set.dart';
import '../model/routine.dart';
import '../model/slot.dart';
import '../wellness/lighter_session.dart';
import '../wellness/readiness.dart';
import '../wellness/readiness_plan_rules.dart';
import '../wellness/workout_readiness.dart';
import 'conditioning.dart';
import 'goal_prescription.dart' show smartMinSets;
import 'slot_edits.dart';

/// What the day's Readiness answer asks of a Smart workout
/// (docs/wellness/READINESS_PLAN.md §11.6): nothing, the weights held
/// ([ReadinessEase.hold]) or a lighter session ([ReadinessEase.lighter]),
/// with the morning's band and score for the line that says so. Kept apart
/// from the plans ahead ([AheadAdjustment]): a race taper and a low
/// morning are different reasons, said differently.
class ReadinessAdjustment {
  const ReadinessAdjustment({
    this.level = ReadinessEase.none,
    this.band,
    this.score,
  });

  static const none = ReadinessAdjustment();

  final ReadinessEase level;
  final ReadinessBand? band;
  final int? score;

  bool get changesAnything => level != ReadinessEase.none;

  bool get lighter => level == ReadinessEase.lighter;

  @override
  bool operator ==(Object other) =>
      other is ReadinessAdjustment &&
      other.level == level &&
      other.band == band &&
      other.score == score;

  @override
  int get hashCode => Object.hash(level, band, score);
}

/// What Readiness changed about a Smart workout, so the screen can show
/// what it was and the started workout can be put back by *Undo*.
class SmartReadiness {
  const SmartReadiness({
    this.adjustment = ReadinessAdjustment.none,
    this.uncut = const {},
    this.patched = const [],
    this.blockBefore,
  });

  static const none = SmartReadiness();

  final ReadinessAdjustment adjustment;

  /// The working sets each cut lift had before the cut, by slot id.
  final Map<String, int> uncut;

  /// The slots given one more rep in reserve.
  final List<String> patched;

  /// The cardio block before it was made easy; `null` when it was not.
  final ConditioningBlock? blockBefore;

  SmartReadiness copyWith({
    Map<String, int>? uncut,
    ConditioningBlock? Function()? blockBefore,
  }) => SmartReadiness(
    adjustment: adjustment,
    uncut: uncut ?? this.uncut,
    patched: patched,
    blockBefore: blockBefore == null ? this.blockBefore : blockBefore(),
  );

  /// Without the cut of the slot [slotId]: the lifter set its sets.
  SmartReadiness withoutCutOf(String slotId) => uncut.containsKey(slotId)
      ? copyWith(uncut: {...uncut}..remove(slotId))
      : this;
}

/// One lift as the Readiness cut sees it: the working sets it would have
/// without the plans ahead ([own]), with them ([ahead], `harder` left
/// out) and whether it is a small lift.
typedef LiftSets = ({int own, int ahead, bool small});

/// The working sets of each of [lifts] on a lighter day (§11.6): the
/// total of their own sets × [ReadinessPlanRules.smartLowSetShare],
/// rounded, taken off one set at a time, small lifts before big ones, the
/// lift with the most sets first and a tie to the later lift, never under
/// [smartMinSets]. A lift the plans ahead cut too gets the smaller of the
/// two counts, not both cuts (rule 2); a race taper keeps its own floor.
List<int> lighterSetCounts(List<LiftSets> lifts) {
  final counts = [for (final lift in lifts) lift.own];
  final total = counts.fold(0, (sum, sets) => sum + sets);
  var over = total - (total * ReadinessPlanRules.smartLowSetShare).round();
  while (over > 0) {
    final index = _toCut(counts, lifts);
    if (index == null) break;
    counts[index]--;
    over--;
  }
  return [
    for (final (index, lift) in lifts.indexed)
      math.min(lift.ahead, counts[index]),
  ];
}

int? _toCut(List<int> counts, List<LiftSets> lifts) {
  for (final small in [true, false]) {
    int? cut;
    for (final (index, count) in counts.indexed) {
      if (lifts[index].small != small || count <= smartMinSets) continue;
      // `>=`: a tie goes to the later lift.
      if (cut == null || count >= counts[cut]) cut = index;
    }
    if (cut != null) return cut;
  }
  return null;
}

/// Working sets of [slot] (warm-ups left out), as the cut counts them.
int workingSetsOf(Slot slot) =>
    slot.sets.where((s) => s.type == SetType.working).length;

/// [slots] made lighter (§11.6): each lift's working sets by
/// [lighterSetCounts] and one more rep in reserve where a target exists.
/// [small] says which lifts are small; [raw] and [aheadOnly] are each
/// slot's working sets as generated and as the plans ahead alone (without
/// `harder`) would leave them, by slot id. The cut runs on the finished
/// workout, so the time it frees is not filled again.
({List<Slot> slots, SmartReadiness readiness}) lighterSlots({
  required List<Slot> slots,
  required List<bool> small,
  required Map<String, int> raw,
  required Map<String, int> aheadOnly,
  required ReadinessAdjustment adjustment,
}) {
  final lifts = <LiftSets>[];
  for (final (index, slot) in slots.indexed) {
    final fitted = workingSetsOf(slot);
    final ahead = math.min(fitted, aheadOnly[slot.id] ?? fitted);
    final aheadCut = math.max(
      0,
      (raw[slot.id] ?? 0) - (aheadOnly[slot.id] ?? 0),
    );
    lifts.add((own: ahead + aheadCut, ahead: ahead, small: small[index]));
  }
  final counts = lighterSetCounts(lifts);
  final uncut = <String, int>{};
  final patched = <String>[];
  final out = <Slot>[];
  for (final (index, slot) in slots.indexed) {
    final before = workingSetsOf(slot);
    var next = slot;
    if (before > 0 && counts[index] < before) {
      uncut[slot.id] = before;
      next = withWorkingCount(slot, counts[index]);
    }
    final eased = withOneMoreInReserve(next);
    if (!identical(eased, next)) patched.add(slot.id);
    out.add(eased);
  }
  return (
    slots: out,
    readiness: SmartReadiness(
      adjustment: adjustment,
      uncut: uncut,
      patched: patched,
    ),
  );
}

/// What a Smart workout starts as on a Readiness day (§11.6, §11.8).
class SmartStart {
  const SmartStart({required this.plan, this.mark, this.removed = const {}});

  /// The plan with every lift at its uncut sets; the cut ones are
  /// [removed], as *Go lighter* removes sets, so *Undo* brings them back.
  final Routine plan;

  /// The workout's mark; `null` on an ordinary day.
  final WorkoutReadiness? mark;

  /// The working sets taken out, by slot id: indexes among its working
  /// sets.
  final Map<String, List<int>> removed;
}

/// [plan], the plan a Smart workout made with [readiness] starts from,
/// as the workout to start: the lifts back at their uncut sets with the
/// cut ones removed, the eased cardio block with what it was before, and
/// the mark that says so. The mark keeps the root applier from cutting
/// the workout a second time, and the tips and progression read it.
SmartStart smartStartOf(Routine plan, SmartReadiness readiness) {
  final adjustment = readiness.adjustment;
  if (!adjustment.changesAnything) return SmartStart(plan: plan);
  final removed = <String, List<int>>{};
  final slots = [
    for (final slot in plan.slots)
      switch (readiness.uncut[slot.id]) {
        final uncut? when workingSetsOf(slot) < uncut => () {
          final kept = workingSetsOf(slot);
          removed[slot.id] = [for (var i = kept; i < uncut; i++) i];
          return withWorkingCount(slot, uncut);
        }(),
        _ => slot,
      },
  ];
  final ids = {for (final slot in slots) slot.id};
  final block = readiness.blockBefore?.slot;
  return SmartStart(
    plan: plan.copyWith(slots: slots),
    removed: removed,
    mark: WorkoutReadiness(
      level: adjustment.level,
      band: adjustment.band,
      score: adjustment.score,
      removed: removed,
      patched: [
        for (final id in readiness.patched)
          if (ids.contains(id)) id,
      ],
      cardio: {
        if (block != null && ids.contains(block.id)) block.id: _setLists(block),
      },
    ),
  );
}

/// The set lists of [slot] as `Slot.toJson` writes them.
Map<String, Object?> _setLists(Slot slot) {
  final json = slot.toJson();
  return {
    for (final key in const ['warmups', 'sets', 'extensions']) key: json[key],
  };
}
