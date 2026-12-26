import '../model/planned_set.dart';
import '../workout_sheet.dart';
import 'set_entry.dart';

/// Where a set sits in its exercise: its kind and its position among the
/// sets of that kind.
typedef SetPlace = ({SetType type, int index});

/// A set row the lifter typed into without ticking it.
class SetDraft {
  const SetDraft({required this.typed, required this.onTick});

  /// Only what the lifter put into the fields: typed, or taken from a tip
  /// or a chip with a tap. The hints an empty field shows (last time, the
  /// suggestion) are not in it.
  final SetEntry typed;

  /// What a tick on the row would log now: [typed], with the row's
  /// suggestions in the fields left empty.
  final SetEntry onTick;
}

/// What a draft makes of its set when the exercise is completed: the set
/// was performed when the lifter entered a load, a count, a time or a
/// distance into it (RIR alone is no set), and it is logged as its tick
/// would log it. A row with nothing entered, however much its hints
/// suggest, was not performed: `null`.
SetEntry? performedEntry(SetDraft? draft) =>
    draft == null || draft.typed.isEmpty || draft.onTick.isEmpty
    ? null
    : draft.onTick;

/// What completing [sheet] logs: each set not logged yet whose draft (in
/// [drafts]) holds something entered, in the order of the sheet. Every
/// other open set stays unlogged, which is what "not done" is.
List<(SetLine, SetEntry)> setsToLogOnCompletion(
  ExerciseSheet sheet,
  Map<SetPlace, SetDraft> drafts,
) => [
  for (final line in sheet.lines)
    if (!line.isLogged)
      if (performedEntry(drafts[(type: line.type, index: line.index)])
          case final entry?)
        (line, entry),
];

/// Whether "Complete exercise" fits [sheet] in a workout in progress: it
/// asks for sets that are not all logged, is neither passed on nor
/// completed already, and a set that counts (not a warm-up) was done:
/// logged, or entered and not ticked ([hasEntered]). An exercise with no
/// such set is skipped, not completed.
bool canCompleteExercise(ExerciseSheet sheet, {bool hasEntered = false}) =>
    sheet.totalCount > 0 &&
    !sheet.isSettled &&
    (hasEntered || sheet.doneCount > 0);
