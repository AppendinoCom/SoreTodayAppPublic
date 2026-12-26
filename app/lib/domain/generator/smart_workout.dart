import '../library/movement.dart';
import '../model/exercise.dart';
import '../model/planned_set.dart';
import '../model/routine.dart';
import '../model/slot.dart';
import '../plan/day_estimate.dart';
import 'ahead_plan.dart';
import 'conditioning.dart';
import 'goal_prescription.dart';
import 'load_advice.dart';
import 'session_target.dart';
import 'slot_edits.dart';
import 'smart_readiness.dart';
import '../wellness/lighter_session.dart';

/// One exercise of a smart workout, what it is for and its weight.
class SmartPick {
  const SmartPick({required this.exercise, required this.muscle, this.load});

  final Exercise exercise;

  /// The muscle it was chosen for.
  final String muscle;

  /// The weight for its working sets; `null` without one.
  final LoadSuggestion? load;

  bool get isCompound => movementOf(exercise).isCompound;
}

/// A proposed session: the plan to train, why, and how long it takes.
/// Every change gives a new workout; the slots keep their ids.
class SmartWorkout {
  const SmartWorkout({
    required this.target,
    required this.routine,
    required this.picks,
    required this.prescription,
    required this.withRir,
    required this.minutes,
    this.conditioning,
    this.ahead = AheadAdjustment.none,
    this.readiness = SmartReadiness.none,
  });

  final SessionTarget target;
  final Routine routine;

  /// One per slot of [routine], in its order.
  final List<SmartPick> picks;
  final GoalPrescription prescription;
  final bool withRir;

  /// The time the lifter asked for.
  final int minutes;
  final ConditioningBlock? conditioning;

  /// What the plans of the next days changed, for the reason shown.
  final AheadAdjustment ahead;

  /// What the day's Readiness changed (READINESS_PLAN.md §11.6), for the
  /// line, the struck-through numbers and the workout's mark.
  final SmartReadiness readiness;

  /// The time it takes: the lifting, with what supersets save, and the
  /// conditioning.
  int get seconds =>
      smartRoutineSeconds(routine) + (conditioning?.seconds ?? 0);

  int get estimatedMinutes => (seconds / 60).ceil();

  int get workSets => countWorkSets(routine);

  /// The working sets before Readiness cut them; [workSets] when it cut
  /// nothing.
  int get uncutWorkSets => workSets + _cutSets;

  /// About how long the session would take without the Readiness cut and
  /// the easier cardio block; [estimatedMinutes] when nothing changed.
  int get uncutEstimatedMinutes {
    if (_cutSets == 0 && readiness.blockBefore == null) {
      return estimatedMinutes;
    }
    final seconds =
        smartRoutineSeconds(routine.copyWith(slots: _uncutSlots)) +
        ((readiness.blockBefore ?? conditioning)?.seconds ?? 0);
    return (seconds / 60).ceil();
  }

  /// The working sets Readiness took off the lift at [index]; 0 when none.
  int cutAt(int index) {
    final slot = routine.slots[index];
    final uncut = readiness.uncut[slot.id];
    final kept = workingSetsOf(slot);
    return uncut == null || uncut <= kept ? 0 : uncut - kept;
  }

  int get _cutSets =>
      [for (var i = 0; i < routine.slots.length; i++) cutAt(i)]
          .fold(0, (sum, n) => sum + n);

  List<Slot> get _uncutSlots => [
    for (final (index, slot) in routine.slots.indexed)
      cutAt(index) == 0
          ? slot
          : withWorkingCount(slot, readiness.uncut[slot.id]!),
  ];

  bool get hasSupersets => routine.slots.any((s) => s.supersetGroup != null);

  SmartWorkout _with({
    List<Slot>? slots,
    List<SmartPick>? picks,
    ConditioningBlock? Function()? conditioning,
    SmartReadiness? readiness,
  }) => SmartWorkout(
    target: target,
    routine: Routine(
      id: routine.id,
      name: routine.name,
      slots: slots ?? routine.slots,
      progression: routine.progression,
    ),
    picks: picks ?? this.picks,
    prescription: prescription,
    withRir: withRir,
    minutes: minutes,
    conditioning: conditioning == null ? this.conditioning : conditioning(),
    ahead: ahead,
    // A block the lifter chose is theirs: nothing to show as eased.
    readiness:
        readiness ??
        (conditioning == null
            ? this.readiness
            : this.readiness.copyWith(blockBefore: () => null)),
  );

  /// Without the exercise at [index]; a superset it was in comes apart.
  SmartWorkout without(int index) => _with(
    slots: tidySupersets([...routine.slots]..removeAt(index)),
    picks: [...picks]..removeAt(index),
  );

  /// The exercise at [from] moved to [to] (the index it ends up at).
  SmartWorkout moved(int from, int to) {
    if (from == to) return this;
    final slots = [...routine.slots];
    final picks = [...this.picks];
    slots.insert(to, slots.removeAt(from));
    picks.insert(to, picks.removeAt(from));
    return _with(slots: tidySupersets(slots), picks: picks);
  }

  /// [exercise] in place of the one at [index], with the same number of
  /// working sets; warm-ups only where it is a big lift.
  SmartWorkout replaced(int index, Exercise exercise, {LoadAdvisor? advisor}) {
    final old = routine.slots[index];
    var slot = withExerciseSets(
      old,
      exercise,
      prescription,
      withRir: withRir,
      keepWarmups: movementOf(exercise).isCompound,
    );
    // A lift made lighter stays lighter with another exercise.
    if (readiness.patched.contains(old.id)) slot = withOneMoreInReserve(slot);
    return _with(
      slots: [...routine.slots]..[index] = slot,
      picks: [...picks]
        ..[index] = SmartPick(
          exercise: exercise,
          muscle: picks[index].muscle,
          load: _loadFor(advisor, exercise, slot, readiness.adjustment),
        ),
    );
  }

  /// [count] working sets for the exercise at [index].
  SmartWorkout withWorkingSets(int index, int count) {
    if (count < 1) return this;
    final slot = routine.slots[index];
    return _with(
      slots: [...routine.slots]..[index] = withWorkingCount(slot, count),
      // The lifter's count is theirs: nothing to put back.
      readiness: readiness.withoutCutOf(slot.id),
    );
  }

  /// [exercise] added at the end, with the goal's sets; [muscle] says what
  /// it is for (its first primary muscle when not given).
  SmartWorkout added(Exercise exercise, {LoadAdvisor? advisor}) {
    final slot = newSlot(
      _freeSlotId(),
      exercise,
      prescription,
      withRir: withRir,
      working: prescription.defaultSets,
    );
    return _with(
      slots: [...routine.slots, slot],
      picks: [
        ...picks,
        SmartPick(
          exercise: exercise,
          muscle: exercise.primaryMuscles.firstOrNull ?? '',
          load: _loadFor(advisor, exercise, slot, readiness.adjustment),
        ),
      ],
    );
  }

  /// Without the conditioning block.
  SmartWorkout withoutConditioning() => _with(conditioning: () => null);

  /// With [block] as its cardio instead of the one it has.
  SmartWorkout withConditioning(ConditioningBlock? block) =>
      _with(conditioning: () => block);

  /// The plan to start: the routine with the weights in the notes of
  /// exercises never done before, and the goal's progression rule.
  Routine planToStart(String name, {String? Function(SmartPick)? noteOf}) =>
      Routine(
        id: routine.id,
        name: name,
        progression: prescription.rule,
        slots: [
          // A warm-up block opens the workout; any other ends it.
          if (_warmUp) ?conditioning?.slot,
          for (final (index, slot) in routine.slots.indexed)
            withNote(slot, noteOf?.call(picks[index])),
          if (!_warmUp) ?conditioning?.slot,
        ],
      );

  bool get _warmUp => conditioning?.placement == CardioBlockPlacement.warmUp;

  String _freeSlotId() {
    final taken = {for (final slot in routine.slots) slot.id};
    var n = routine.slots.length + 1;
    while (taken.contains('s$n')) {
      n++;
    }
    return 's$n';
  }
}

LoadSuggestion? _loadFor(
  LoadAdvisor? advisor,
  Exercise exercise,
  Slot slot,
  ReadinessAdjustment readiness,
) => advisor?.suggest(exercise, [
  for (final set in slot.sets)
    if (set.type == SetType.working) set,
], ease: readiness.level);

/// Rest after the first exercise of a superset, before the second.
const supersetSwitchSeconds = 15;

/// Seconds the slots of [routine] take, where a superset's first exercise
/// rests only [supersetSwitchSeconds] before its partner.
int smartRoutineSeconds(Routine routine) {
  var seconds = estimateDaySeconds(routine);
  final slots = routine.slots;
  for (var i = 0; i + 1 < slots.length; i++) {
    final group = slots[i].supersetGroup;
    if (group == null || slots[i + 1].supersetGroup != group) continue;
    final first = slots[i].sets.where((s) => s.type == SetType.working);
    final rounds = slots[i + 1].sets
        .where((s) => s.type == SetType.working)
        .length;
    for (final set in first.take(rounds)) {
      final rest = set.restSeconds ?? 120;
      if (rest > supersetSwitchSeconds) {
        seconds -= rest - supersetSwitchSeconds;
      }
    }
  }
  return seconds;
}
