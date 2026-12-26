import '../../model/program.dart';
import '../../model/routine.dart';
import '../../model/slot_change.dart';
import '../../program_resolver.dart';

/// A program as the lifter trains it: its plan with their swaps on it, in
/// one cycle of the run.
class RunPlan {
  const RunPlan(this.program, {this.swaps = const [], this.cycle = 1});

  final Program program;
  final List<SlotChange> swaps;
  final int cycle;

  /// The day in [week]; `null` when the program has no such day.
  Routine? day(int week, String dayId) =>
      program.days.any((day) => day.id == dayId)
      ? resolveRunDay(
          program,
          swaps,
          cycle: cycle,
          weekNumber: week,
          dayId: dayId,
        )
      : null;
}
