import 'package:collection/collection.dart';

import '../../builtin/former_exercises.dart';
import '../../model/exercise.dart';
import '../../model/program.dart';
import '../../model/slot_change.dart';
import '../edit/program_edit.dart';
import '../edit/program_parts.dart';
import 'copied_sets.dart';
import 'exercise_refresh.dart';
import 'former_ids.dart';
import 'own_exercises.dart';
import 'pinned_defaults.dart';
import 'program_changes.dart';
import 'program_merge.dart';
import 'run_plan.dart';
import 'update_selection.dart';

/// What a newer version does to the lifter's copy of a program.
enum ProgramUpdateKind {
  /// The lifter never changed the plan: it becomes the new version.
  plain,

  /// The lifter changed the plan, or has exercises the new version lacks:
  /// theirs stays, the rest is new.
  keepsEdits,

  /// The lifter changed the plan in a way the new version cannot be laid
  /// under: taking it means losing the edits.
  losesEdits,
}

/// An update of a stored program, worked out and not yet done.
class ProgramUpdate {
  const ProgramUpdate({
    required this.kind,
    required this.program,
    required this.original,
    required this.changes,
    required this.swaps,
    required this.canChoose,
    this.own = const [],
    this.exercises = const [],
    this.renames = const [],
    this.formerSlots = const {},
  });

  final ProgramUpdateKind kind;

  /// The plan after the update.
  final Program program;

  /// The new version as it came, the one a reset goes back to.
  final Program original;

  /// What reads differently, with the lifter's swaps on it.
  final List<PlanChange> changes;

  /// Whether the two versions can be combined, so the lifter can take the
  /// changes exercise by exercise.
  final bool canChoose;

  /// The exercises the new version does not have and no earlier one had.
  /// They stay, each until the lifter says otherwise; none when the two
  /// versions cannot be combined.
  final List<OwnExercise> own;

  /// The lifter's swaps that still have their slot, following the sets of
  /// the new version (see [withoutCopiedSets]).
  final List<SlotChange> swaps;

  /// The exercises the app has that get another name, video, note or
  /// other substitutions, or the equipment nobody knew.
  final List<ExerciseRefresh> exercises;

  /// The exercises of the plan that go by another name from now on.
  final List<ExerciseRename> renames;

  /// Slots of the copy that have another id in the new version. What was
  /// logged under the old one belongs to the new.
  final FormerIds formerSlots;
}

/// Works out how [latest] gets into the lifter's copy of it.
///
/// [stored] is the plan now and [original] the version it was brought in
/// as (`null` when that is not known, which counts as edited past telling
/// what). The copy keeps its own id: the log and the run are kept under
/// it, also where the app now calls the program otherwise. [known] are the
/// exercises the app has, [former] what earlier versions said about them
/// and [others] the lifter's other programs (see [refreshedExercises]).
/// [cycle] is the one the lifter is in, whose swaps the changes are told
/// with, and [selection] what they do not want of the update.
ProgramUpdate planProgramUpdate({
  required Program stored,
  required Program? original,
  required Program latest,
  required List<SlotChange> swaps,
  required Map<String, Exercise> known,
  FormerExercises former = const FormerExercises(),
  Iterable<OtherProgram> others = const [],
  int cycle = 1,
  UpdateSelection selection = const UpdateSelection(),
}) {
  final ids = former.idsBefore(latest.exercises);
  final slots = formerSlotsOf(stored, ids);
  final knownBefore = knownToday(known, ids);
  final before = _runToday(
    RunPlan(stored, swaps: swaps, cycle: cycle),
    ids: ids,
    slots: slots,
    known: knownBefore,
  );
  final base = original == null ? null : _planToday(original, ids, knownBefore);
  final exercises = refreshedExercises(
    latest,
    known: known,
    former: former,
    others: others,
  );
  final knownAfter = {
    for (final exercise in latest.exercises) exercise.id: exercise,
    ...known,
    for (final refresh in exercises) refresh.to.id: refresh.to,
  };
  final fresh = withPinnedDefaults(
    withPlan(latest, id: stored.id),
    knownAfter,
  ).withExercises(const []);
  final dropped = base == null
      ? const <String>{}
      : droppedSlots(
          fresh,
          before,
          base: base,
          shipped: former.slotsBefore(latest.id),
        );
  final merged = base == null
      ? null
      : mergeProgram(
          mine: before.program,
          base: base,
          theirs: fresh,
          dropped: dropped,
          selection: selection,
        );
  final after = _runAfter(
    merged ?? fresh,
    before,
    base: base,
    selection: selection,
  );
  final own = merged == null
      ? const <OwnExercise>[]
      : exercisesNotIn(fresh, before, known: knownAfter, dropped: dropped);
  final isUntouched =
      base != null && _isSamePlan(before.program, base) && own.isEmpty;
  return ProgramUpdate(
    kind: switch (merged) {
      _ when isUntouched => ProgramUpdateKind.plain,
      null => ProgramUpdateKind.losesEdits,
      _ => ProgramUpdateKind.keepsEdits,
    },
    program: after.program,
    original: fresh,
    changes: planChanges(
      before,
      after,
      exercises: knownBefore,
      exercisesAfter: knownAfter,
    ),
    swaps: after.swaps,
    canChoose: merged != null,
    own: own,
    exercises: exercises,
    renames: exerciseRenames(
      stored,
      ids,
      refreshes: exercises,
      known: known,
      knownAfter: knownAfter,
    ),
    formerSlots: slots,
  );
}

/// [program] with the ids and the words of today (see [withIdsOfToday]).
Program _planToday(
  Program program,
  FormerIds ids,
  Map<String, Exercise> known,
) => withIdsOfToday(withFormerDefaults(program, ids, known: known), ids);

/// The [stored] run, its plan and its swaps, with the ids of today.
RunPlan _runToday(
  RunPlan stored, {
  required FormerIds ids,
  required FormerIds slots,
  required Map<String, Exercise> known,
}) {
  final program = _planToday(stored.program, ids, known);
  return RunPlan(
    program,
    swaps: withoutPinsOfSwapped(
      [
        for (final swap in stored.swaps)
          changeOfToday(swap, slots: slots, exercises: ids),
      ],
      before: withIdsOfToday(stored.program, ids),
      after: program,
    ),
    cycle: stored.cycle,
  );
}

/// [program], the plan after the update, with the lifter's swaps on the plan
/// [before] it.
RunPlan _runAfter(
  Program program,
  RunPlan before, {
  required Program? base,
  required UpdateSelection selection,
}) => RunPlan(
  program,
  swaps: withoutPinsOfSwapped(
    withoutCopiedSets(
      swapsStillInPlan(program, before.swaps),
      plans: [before.program, ?base],
      left: selection.left,
    ),
    before: before.program,
    after: program,
  ),
  cycle: before.cycle,
);

bool _isSamePlan(Program a, Program b) => const DeepCollectionEquality().equals(
  a.withExercises(const []).toJson(),
  b.withExercises(const []).toJson(),
);
