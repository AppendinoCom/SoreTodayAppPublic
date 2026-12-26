import 'package:collection/collection.dart';

import '../model/planned_set.dart';
import '../model/routine.dart';
import '../model/slot.dart';
import '../model/workout.dart';
import '../stats/exercise_sessions.dart';

/// One set logged at a value of a [ChoiceScale]: what it was, how hard
/// that is on the scale and how many reps were done.
class ChoiceSet {
  const ChoiceSet({
    required this.label,
    required this.difficulty,
    required this.at,
    required this.workoutId,
    this.reps,
  });

  /// The label as the list has it now (the logged one when renamed since).
  final String label;

  /// 0 for the easiest value of the list, one more for each harder one.
  final int difficulty;
  final DateTime at;
  final String workoutId;
  final int? reps;
}

/// The work sets of [session] that name a value of [scale]. A set whose
/// label is not on the list (typed before, or since removed) is left out:
/// it has no place on the scale.
List<ChoiceSet> choiceSetsOf(ExerciseSession session, ChoiceScale scale) => [
  for (final set in session.workSets)
    if (scale.indexOf(set.weightText) case final index?)
      ChoiceSet(
        label: scale.values[index].label,
        difficulty: scale.difficultyOf(set.weightText)!,
        at: session.at,
        workoutId: session.workoutId,
        reps: set.reps,
      ),
];

/// The hardest set of each session, for the progress view: of equally hard
/// ones the one with most reps. Sessions without a set on the scale are
/// left out. Oldest first, as [sessions] are.
List<ChoiceSet> choiceProgressOf(
  List<ExerciseSession> sessions,
  ChoiceScale scale,
) => [
  for (final session in sessions)
    ?choiceSetsOf(session, scale).fold<ChoiceSet?>(null, _harder),
];

/// The bests of an exercise logged on a [ChoiceScale].
class ChoiceRecords {
  const ChoiceRecords({required this.hardest, required this.mostReps});

  /// The hardest value ever used, with the most reps done at it.
  final ChoiceSet? hardest;

  /// The most reps done at each value used, hardest value first.
  final List<ChoiceSet> mostReps;

  bool get isEmpty => hardest == null;
}

ChoiceRecords choiceRecordsOf(
  List<ExerciseSession> sessions,
  ChoiceScale scale,
) {
  final best = <int, ChoiceSet>{};
  ChoiceSet? hardest;
  for (final session in sessions) {
    for (final set in choiceSetsOf(session, scale)) {
      hardest = _harder(hardest, set);
      final known = best[set.difficulty];
      if (known == null || (set.reps ?? 0) > (known.reps ?? 0)) {
        best[set.difficulty] = set;
      }
    }
  }
  return ChoiceRecords(
    hardest: hardest,
    mostReps: best.values.sortedBy<num>((set) => -set.difficulty),
  );
}

/// Of two sets the harder one; of equally hard ones the one with more
/// reps, and of those the earlier one (the record was set first there).
ChoiceSet _harder(ChoiceSet? best, ChoiceSet set) {
  if (best == null) return set;
  if (set.difficulty != best.difficulty) {
    return set.difficulty > best.difficulty ? set : best;
  }
  return (set.reps ?? 0) > (best.reps ?? 0) ? set : best;
}

/// A suggestion to move one step harder on the list.
class ChoiceTip {
  const ChoiceTip({required this.value, required this.from, this.reps});

  /// The value to try.
  final ChoiceValue value;

  /// The value last time's set was done at.
  final String from;

  /// The reps done at [from].
  final int? reps;
}

/// The next harder value for a working set whose last time ([previous])
/// reached the top of its planned rep range with reps to spare (a logged
/// RIR of at least one, or none logged). `null` when the range was not
/// reached, the set went to failure, the plan has no range, or
/// [previous] was the hardest value. On an assistance band ladder the
/// hardest value is no band at all; past it the lifter adds weight.
ChoiceTip? choiceTipOf(
  ChoiceScale scale, {
  required PlannedSet? planned,
  required LoggedSet? previous,
}) {
  final top = planned?.reps?.max;
  final reps = previous?.reps;
  if (planned?.type != SetType.working || top == null || reps == null) {
    return null;
  }
  if (reps < top) return null;
  if (previous?.rir case final rir? when rir < 1) return null;
  final next = scale.harderThan(previous?.weightText);
  if (next == null) return null;
  return ChoiceTip(value: next, from: previous!.weightText!, reps: reps);
}

/// The list [exerciseId] is logged on, from the first of [plans] that has
/// it in choice mode with a list. The caller orders [plans] (the newest
/// workout's plan first, then programs and routines).
ChoiceScale? choiceScaleFor(String exerciseId, Iterable<Routine> plans) {
  for (final plan in plans) {
    for (final slot in plan.slots) {
      if (slot.exerciseId != exerciseId) continue;
      if (slot.inputMode != SetInputMode.choice) continue;
      final scale = slot.choiceScale;
      if (!scale.isEmpty) return scale;
    }
  }
  return null;
}
