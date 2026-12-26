import '../model/program.dart';
import '../model/workout.dart';

/// The kind of every week of the lifter's programs, to tell which earlier
/// workouts were done in an intro or a deload week. Read from the programs
/// as they are now, so marking a week later counts for what was logged in
/// it already.
class WeekKinds {
  const WeekKinds([this._byProgram = const {}]);

  factory WeekKinds.of(Iterable<Program> programs) => WeekKinds({
    for (final program in programs)
      if (program.weeks.any((week) => week.kind.isEasy))
        program.id: [for (final week in program.weeks) week.kind],
  });

  /// Program id to the kind of each of its weeks, in order. Programs with
  /// normal weeks only are left out.
  final Map<String, List<WeekKind>> _byProgram;

  /// The kind of the week a workout at [position] was done in; normal
  /// outside a program, for a program no longer known and past its weeks.
  WeekKind of(ProgramPosition? position) {
    if (position == null) return WeekKind.normal;
    final kinds = _byProgram[position.programId];
    final index = position.weekNumber - 1;
    if (kinds == null || index < 0 || index >= kinds.length) {
      return WeekKind.normal;
    }
    return kinds[index];
  }
}
