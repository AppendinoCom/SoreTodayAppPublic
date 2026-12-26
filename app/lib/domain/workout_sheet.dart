import 'model/planned_set.dart';
import 'model/previous_performance.dart';
import 'model/routine.dart';
import 'model/slot.dart';
import 'model/workout.dart';
import 'tips/tip_history.dart';
import 'workout_sheet/previous_values.dart';
import 'workout_sheet/sheet_order.dart';

/// One set of a workout as the lifter sees it: what the plan asks for, what
/// was logged, and what was done in the same set last time.
class SetLine {
  const SetLine({
    required this.type,
    required this.index,
    this.planned,
    this.logged,
    this.previous,
    this.reference,
    this.isExtra = false,
    this.hasPlannedLoad = false,
  });

  final SetType type;

  /// Position among the sets of the same [type] of its exercise, from 0.
  final int index;

  /// What the plan asks for. A set beyond the plan carries the plan of the
  /// last planned set of its kind, if there is one.
  final PlannedSet? planned;
  final LoggedSet? logged;
  final LoggedSet? previous;

  /// What the set's empty fields show and an untyped tick logs: the best
  /// earlier performance of this set by the old app's rule (see
  /// [previousValueOf]); the set of last time when no history was given.
  /// What the plan asks for when it [hasPlannedLoad].
  final LoggedSet? reference;

  /// The plan gives the load itself, as a percentage of a known one-rep
  /// max (see `withPercentReferences`).
  final bool hasPlannedLoad;

  /// A set on top of the plan: added by the lifter or logged beyond it.
  final bool isExtra;

  bool get isLogged => logged != null;
  bool get isWarmup => type == SetType.warmup;

  /// A drop set, partials, a hold, myo-reps or another set extension.
  bool get isExtension => type != SetType.warmup && type != SetType.working;

  /// The same set starting from [load], the plan's own.
  SetLine withPlannedLoad(LoggedSet load) => SetLine(
    type: type,
    index: index,
    planned: planned,
    logged: logged,
    previous: previous,
    reference: load,
    isExtra: isExtra,
    hasPlannedLoad: true,
  );
}

/// One exercise of a workout with its sets lined up.
class ExerciseSheet {
  const ExerciseSheet({
    required this.exerciseId,
    required this.lines,
    this.slot,
    this.slotId,
    this.previous,
    this.isSkipped = false,
    this.isSwapped = false,
    this.extraSets = const {},
    this.removedSets = const {},
    this.ownInputMode,
    this.completedAt,
  });

  /// The exercise done, which may stand in for the slot's own.
  final String exerciseId;

  /// The slot of the plan it is done for; `null` outside the plan.
  final Slot? slot;

  /// The slot its sets are logged under: [slot], or for an exercise outside
  /// today's plan the slot it once replaced, if any.
  final String? slotId;
  final List<SetLine> lines;
  final PreviousPerformance? previous;

  /// The lifter passed on the exercise in this workout.
  final bool isSkipped;

  /// Done in place of the slot's exercise in this workout only.
  final bool isSwapped;

  /// Sets the lifter added on top of the plan, per kind of set.
  final Map<SetType, int> extraSets;

  /// Sets taken out of this workout (see `WorkoutExercise.removedSets`):
  /// they have no line.
  final Map<SetType, List<int>> removedSets;

  /// When the lifter completed the exercise with sets of the plan open
  /// (see `WorkoutExercise.completedAt`).
  final DateTime? completedAt;

  /// Completed by the lifter before every planned set was logged: the
  /// sets not logged are not done, and nothing more is asked of it.
  bool get isEndedEarly => completedAt != null;

  /// The lifter closed the exercise before its sets were all logged:
  /// passed on it, or completed it early. Its open sets are not done.
  bool get isClosed => isSkipped || isEndedEarly;

  /// Tells the sheets of a workout apart.
  String get key => '${slotId ?? ''}/$exerciseId';

  /// How an exercise outside the plan is logged, from the exercise itself;
  /// a slot's own mode wins over it.
  final SetInputMode? ownInputMode;

  SetInputMode get inputMode =>
      slot?.inputMode ?? ownInputMode ?? SetInputMode.numeric;

  /// Added by the lifter during the workout, outside any plan.
  bool get isOutsidePlan => slot == null && slotId == null;

  /// The sets that count: everything but warm-ups.
  Iterable<SetLine> get countedLines => lines.where((line) => !line.isWarmup);

  int get totalCount => countedLines.length;
  int get doneCount => countedLines.where((line) => line.isLogged).length;

  /// Every counted set is logged. An exercise with nothing to count (a
  /// slot without sets) is never complete on its own.
  bool get isComplete => totalCount > 0 && doneCount == totalCount;

  /// Nothing more to do here: complete, completed early or passed on.
  bool get isSettled => isComplete || isClosed;

  /// The counted sets the exercise asks for: all of them, but no more
  /// than were done once it is completed early or passed on.
  int get askedCount => isClosed ? doneCount : totalCount;

  /// The exercise is one of a superset of the plan.
  String? get supersetGroup => slot?.supersetGroup;

  /// The same exercise with [lines] for its sets.
  ExerciseSheet withLines(List<SetLine> lines) => ExerciseSheet(
    exerciseId: exerciseId,
    lines: lines,
    slot: slot,
    slotId: slotId,
    previous: previous,
    isSkipped: isSkipped,
    isSwapped: isSwapped,
    extraSets: extraSets,
    removedSets: removedSets,
    ownInputMode: ownInputMode,
    completedAt: completedAt,
  );
}

/// Lines up a workout against the [plan] of its day: one sheet per planned
/// slot in plan order, then whatever was trained outside the plan, unless
/// the lifter put them in an order of their own for this workout.
///
/// The exercise of a slot is the last one the workout has for it, so a swap
/// made during the workout takes the slot's place; what was logged for the
/// slot before the swap follows it as a sheet of its own.
///
/// An exercise outside the plan among [distanceIds] (the exercises logged
/// by time and distance) is logged that way; any other, by weight and reps.
List<ExerciseSheet> buildWorkoutSheets({
  required Routine? plan,
  required Workout workout,
  Map<String, PreviousPerformance> previous = const {},
  TrainingHistory? history,
  Set<String> distanceIds = const {},
}) {
  final slotIds = {for (final slot in plan?.slots ?? const <Slot>[]) slot.id};
  final sheets = <ExerciseSheet>[];
  for (final slot in plan?.slots ?? const <Slot>[]) {
    final done = [
      for (final exercise in workout.exercises)
        if (exercise.slotId == slot.id) exercise,
    ];
    final current = done.lastOrNull;
    final exerciseId = current?.exerciseId ?? slot.exerciseId;
    sheets.add(
      _sheet(
        exerciseId,
        slot: slot,
        done: current,
        isSwapped: exerciseId != slot.exerciseId,
        previous: previous[exerciseId],
        history: history,
      ),
    );
    for (final earlier in done.take(done.isEmpty ? 0 : done.length - 1)) {
      if (earlier.sets.isEmpty) continue;
      sheets.add(
        _sheet(
          earlier.exerciseId,
          slotId: slot.id,
          done: earlier,
          previous: previous[earlier.exerciseId],
          history: history,
        ),
      );
    }
  }
  for (final exercise in workout.exercises) {
    if (slotIds.contains(exercise.slotId)) continue;
    sheets.add(
      _sheet(
        exercise.exerciseId,
        slotId: exercise.slotId,
        done: exercise,
        previous: previous[exercise.exerciseId],
        history: history,
        ownInputMode: distanceIds.contains(exercise.exerciseId)
            ? SetInputMode.distance
            : null,
      ),
    );
  }
  return orderSheets(sheets, workout.exerciseOrder);
}

ExerciseSheet _sheet(
  String exerciseId, {
  Slot? slot,
  String? slotId,
  WorkoutExercise? done,
  bool isSwapped = false,
  PreviousPerformance? previous,
  TrainingHistory? history,
  SetInputMode? ownInputMode,
}) {
  // Sets are added to an exercise of the plan, or to one the lifter put
  // into the workout themselves; not to what is left of a slot's earlier
  // exercise after a swap.
  final takesSets = slot != null || slotId == null;
  final extraSets = takesSets
      ? done?.extraSets ?? const <SetType, int>{}
      : const <SetType, int>{};
  final removedSets = done?.removedSets ?? const <SetType, List<int>>{};
  return ExerciseSheet(
    exerciseId: exerciseId,
    slot: slot,
    slotId: slot?.id ?? slotId,
    lines: _lines(
      slot?.sets ?? const [],
      done?.sets ?? const [],
      previous?.sets ?? const [],
      extraSets,
      removedSets,
      _referenceOf(
        history?.of(exerciseId, slotId: slot?.id ?? slotId),
        byText: (slot?.inputMode ?? ownInputMode) == SetInputMode.text,
      ),
    ),
    previous: previous,
    isSkipped: done?.isSkipped ?? false,
    completedAt: done?.completedAt,
    isSwapped: isSwapped,
    ownInputMode: ownInputMode,
    extraSets: extraSets,
    removedSets: removedSets,
  );
}

/// The planned sets in plan order, each kind followed by the sets beyond
/// the plan: the ones the lifter added and any logged past those. Sets
/// the lifter took out of the workout are left out.
List<SetLine> _lines(
  List<PlannedSet> planned,
  List<LoggedSet> logged,
  List<LoggedSet> previous,
  Map<SetType, int> extraSets,
  Map<SetType, List<int>> removedSets,
  _Reference? referenceOf,
) {
  bool isRemoved(SetType type, int index) =>
      removedSets[type]?.contains(index) ?? false;
  LoggedSet? find(List<LoggedSet> sets, SetType type, int index) {
    for (final set in sets) {
      if (set.type == type && set.index == index) return set;
    }
    return null;
  }

  SetLine line(
    SetType type,
    int index,
    PlannedSet? plan, {
    bool isExtra = false,
  }) => SetLine(
    type: type,
    index: index,
    planned: plan,
    logged: find(logged, type, index),
    previous: find(previous, type, index),
    reference: referenceOf == null
        ? find(previous, type, index)
        : referenceOf(type, index),
    isExtra: isExtra,
  );

  final plannedCount = <SetType, int>{};
  final lastPlanned = <SetType, PlannedSet>{};
  final lines = <SetLine>[];
  for (final set in planned) {
    final index = plannedCount.update(
      set.type,
      (n) => n + 1,
      ifAbsent: () => 1,
    );
    lastPlanned[set.type] = set;
    if (isRemoved(set.type, index - 1)) continue;
    lines.add(line(set.type, index - 1, set));
  }
  for (final type in SetType.values) {
    final base = plannedCount[type] ?? 0;
    var count = base + (extraSets[type] ?? 0);
    for (final set in logged) {
      if (set.type == type && set.index >= count) count = set.index + 1;
    }
    if (count == base) continue;
    // After the last line of this kind; without one, after the kinds
    // that come before it.
    final ofKind = lines.lastIndexWhere((l) => l.type == type);
    final after = ofKind >= 0
        ? ofKind
        : lines.lastIndexWhere((l) => l.type.index <= type.index);
    lines.insertAll(after + 1, [
      for (var index = base; index < count; index++)
        if (!isRemoved(type, index))
          line(type, index, lastPlanned[type], isExtra: true),
    ]);
  }
  return lines;
}

typedef _Reference = LoggedSet? Function(SetType type, int index);

/// The placeholders of one exercise from its [history]; `null` without
/// one, and the sets of last time stand in.
_Reference? _referenceOf(ExerciseHistory? history, {required bool byText}) =>
    history == null
    ? null
    : (type, index) => previousValueOf(history, type, index, byText: byText);
