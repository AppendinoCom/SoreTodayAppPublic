import '../model/program.dart';
import '../model/routine.dart';
import '../model/slot_change.dart';
import '../model/workout.dart';
import '../program_resolver.dart';
import 'skipped_day.dart';

/// The day a lifter chose to train next instead of the one the run would
/// offer: "skip leg day, do week 3 upper now".
///
/// It holds until a workout is started after [setAt]; from then on the run
/// follows what was trained last again.
class RunPointer {
  const RunPointer({
    required this.weekNumber,
    required this.dayId,
    required this.setAt,
  });

  final int weekNumber;
  final String dayId;
  final DateTime setAt;
}

/// A lifter following a program: the cycle they are in and what they have
/// changed about the plan along the way.
class ProgramRun {
  const ProgramRun({
    required this.program,
    required this.cycle,
    this.changes = const [],
    this.pausedAt,
    this.pointer,
    this.startsOn,
    this.skipped = const [],
  });

  final Program program;

  /// How many times the program has been started, counting from 1.
  final int cycle;
  final List<SlotChange> changes;

  /// Set while the lifter trains outside the program for a while.
  final DateTime? pausedAt;

  /// The day the lifter moved "up next" to, if they did.
  final RunPointer? pointer;

  /// The day the run begins when that is still to come: a coach or the web
  /// started it for a later day (`started_at` of the run). Until then the
  /// run waits as a paused one does.
  final DateTime? startsOn;

  /// Days the lifter skipped, of every cycle; [RunProgress] reads the
  /// current cycle's.
  final List<SkippedDay> skipped;

  /// The same run with [skipped] as its skipped days.
  ProgramRun withSkipped(List<SkippedDay> skipped) => ProgramRun(
    program: program,
    cycle: cycle,
    changes: changes,
    pausedAt: pausedAt,
    pointer: pointer,
    startsOn: startsOn,
    skipped: skipped,
  );

  /// The run waits: paused, or not begun yet.
  bool get isPaused => pausedAt != null || startsOn != null;

  /// A program without weeks is one week repeated.
  int get weekCount => program.weeks.isEmpty ? 1 : program.weeks.length;

  /// What the program says about a week: its block label and note. Empty
  /// for a program without weeks.
  ProgramWeek week(int weekNumber) =>
      weekNumber >= 1 && weekNumber <= program.weeks.length
      ? program.weeks[weekNumber - 1]
      : const ProgramWeek();

  /// The plan of one day of this cycle, the lifter's changes applied.
  Routine day(int weekNumber, String dayId) => resolveRunDay(
    program,
    changes,
    cycle: cycle,
    weekNumber: weekNumber,
    dayId: dayId,
  );

  ProgramPosition position(int weekNumber, String dayId) => ProgramPosition(
    programId: program.id,
    cycle: cycle,
    weekNumber: weekNumber,
    dayId: dayId,
  );
}

/// The day [startedAt] falls on when it is after [now]'s day, else `null`:
/// a run started for a later day has not begun yet.
DateTime? startsOnOf(DateTime startedAt, DateTime now) {
  final local = startedAt.toLocal();
  final start = DateTime(local.year, local.month, local.day);
  return start.isAfter(DateTime(now.year, now.month, now.day)) ? start : null;
}
