import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../data/providers.dart';
import '../../../domain/model/program.dart';
import '../../../domain/model/routine.dart';
import '../../../domain/model/slot_change.dart';
import '../../../domain/plan/edit/apply_day_edit.dart';
import '../../../domain/plan/edit/edit_reach.dart';
import '../../../domain/plan/edit/plan_problems.dart';
import '../../../domain/plan/edit/program_edit.dart';
import '../../../domain/plan/edit/program_parts.dart';
import '../../../domain/program_resolver.dart';

/// New ids for programs, days and slots; a test puts its own here.
final editIdsProvider = Provider<String Function()>((ref) => const Uuid().v7);

/// A program being edited: the plan as it is stored and the draft the
/// lifter is working on. Nothing reaches the database before a save.
class EditSession {
  const EditSession({
    required this.saved,
    required this.savedChanges,
    required this.program,
    required this.changes,
    required this.cycle,
    required this.isActive,
    required this.lastTrainedWeek,
    this.trainedDayIds = const {},
    this.imported,
  });

  final Program saved;
  final List<SlotChange> savedChanges;

  /// The draft and the lifter's swaps as they stand with it.
  final Program program;
  final List<SlotChange> changes;

  /// The cycle the program's run is in; 1 when it was never started.
  final int cycle;

  /// Whether this is the program the lifter follows now.
  final bool isActive;

  /// The last week of the current cycle with a workout in it; 0 for none.
  /// Weeks up to it keep their numbers, so the log stays with its week.
  final int lastTrainedWeek;

  /// The days with a workout in any cycle of the program.
  final Set<String> trainedDayIds;

  /// The plan as it was brought in; `null` for the lifter's own program.
  final Program? imported;

  bool get hasWeeks => program.weeks.isNotEmpty;
  int get weekCount => weekCountOf(program);

  bool get isDirty =>
      _text(program) != _text(saved) ||
      jsonEncode([for (final change in changes) change.toJson()]) !=
          jsonEncode([for (final change in savedChanges) change.toJson()]);

  /// The draft differs from the version the program was brought in as.
  bool get canReset => imported != null && _text(imported!) != _text(program);

  List<PlanProblem> get problems => problemsOfProgram(program);

  /// A day of the draft as the run shows it in [week], swaps included.
  Routine day(int week, String dayId) => resolveRunDay(
    program,
    changes,
    cycle: cycle,
    weekNumber: week,
    dayId: dayId,
  );

  /// A day the log names stays in the program; it can be emptied into a
  /// rest day.
  bool canRemoveDay(String dayId) => !trainedDayIds.contains(dayId);

  /// A week can go, or get a copy behind it, only where no trained week
  /// would change its number.
  bool canRemoveWeek(int week) => week > lastTrainedWeek;
  bool canDuplicateWeek(int week) => week >= lastTrainedWeek;

  EditSession _with(Program program, List<SlotChange> changes) => EditSession(
    saved: saved,
    savedChanges: savedChanges,
    program: program,
    changes: changes,
    cycle: cycle,
    isActive: isActive,
    lastTrainedWeek: lastTrainedWeek,
    trainedDayIds: trainedDayIds,
    imported: imported,
  );

  static String _text(Program program) => jsonEncode(program.toJson());
}

class ProgramNotFound implements Exception {
  const ProgramNotFound();
}

/// The edit of the program with the given id. It lives while an editor
/// screen of that program is open; the program editor and a day editor
/// opened from it share it.
final editSessionProvider = AsyncNotifierProvider.autoDispose
    .family<EditSessionController, EditSession, String>(
      EditSessionController.new,
    );

class EditSessionController extends AsyncNotifier<EditSession> {
  EditSessionController(this.programId);

  final String programId;

  @override
  Future<EditSession> build() async {
    final stored = await ref
        .read(programRepositoryProvider)
        .forEditing(programId);
    if (stored == null) throw const ProgramNotFound();
    final workouts = await ref
        .read(workoutRepositoryProvider)
        .ofRun(programId, stored.cycle);
    return EditSession(
      saved: stored.program,
      savedChanges: stored.changes,
      program: stored.program,
      changes: stored.changes,
      cycle: stored.cycle,
      isActive: stored.isActive,
      trainedDayIds: stored.trainedDayIds,
      imported: stored.imported,
      lastTrainedWeek: workouts
          .map((workout) => workout.position?.weekNumber ?? 0)
          .fold(0, math.max),
    );
  }

  EditSession get _session => state.requireValue;

  /// Changes the draft. Swaps of slots the change took out go with them.
  void edit(Program Function(Program program) change) {
    final program = change(_session.program);
    state = AsyncData(
      _session._with(program, swapsStillInPlan(program, _session.changes)),
    );
  }

  /// Puts an edited day into the draft, for the weeks of [reach].
  void applyDay(int week, String dayId, Routine draft, EditReach reach) {
    final edited = applyDayEdit(
      program: _session.program,
      changes: _session.changes,
      cycle: _session.cycle,
      week: week,
      dayId: dayId,
      draft: draft,
      reach: reach,
    );
    state = AsyncData(_session._with(edited.program, edited.changes));
  }

  /// A copy of [week] behind it; later swaps of this cycle move along.
  void duplicateWeekAt(int week) => _editWeeks(
    duplicateWeek(_session.program, week),
    fromWeek: week + 1,
    by: 1,
  );

  void removeWeekAt(int week) => _editWeeks(
    _session.weekCount == 1
        ? flattenWeeks(_session.program)
        : removeWeek(_session.program, week),
    fromWeek: week + 1,
    by: -1,
  );

  void _editWeeks(Program program, {required int fromWeek, required int by}) {
    final swaps = shiftSwaps(
      _session.changes,
      cycle: _session.cycle,
      fromWeek: fromWeek,
      by: by,
    );
    state = AsyncData(
      _session._with(program, swapsStillInPlan(program, swaps)),
    );
  }

  /// Makes the draft the version the program was brought in as. Like any
  /// other edit it is not stored before a save.
  void resetToImported() {
    final imported = _session.imported;
    if (imported != null) edit((_) => imported);
  }

  /// Puts the draft back to an [earlier] state of it, for an undo.
  void restore(EditSession earlier) =>
      state = AsyncData(_session._with(earlier.program, earlier.changes));

  void discard() =>
      state = AsyncData(_session._with(_session.saved, _session.savedChanges));

  /// Stores the draft. Returns `false`, storing nothing, while it has a
  /// problem.
  Future<bool> save() async {
    final session = _session;
    if (session.problems.isNotEmpty) return false;
    final programs = ref.read(programRepositoryProvider);
    await programs.saveEdited(session.program, session.changes);
    if (weekCountOf(session.program) != weekCountOf(session.saved)) {
      // "Up next" may point at a week that moved or is gone.
      await programs.setPointer(programId, null);
    }
    if (!ref.mounted) return true;
    state = AsyncData(
      EditSession(
        saved: session.program,
        savedChanges: session.changes,
        program: session.program,
        changes: session.changes,
        cycle: session.cycle,
        isActive: session.isActive,
        lastTrainedWeek: session.lastTrainedWeek,
        trainedDayIds: session.trainedDayIds,
        imported: session.imported,
      ),
    );
    // The plan changed for every screen that shows it.
    ref.read(dataEpochProvider.notifier).bump();
    return true;
  }
}
