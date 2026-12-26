import '../model/program.dart';
import '../model/workout.dart';

/// The name a program gives the day at [position], which a week may have
/// changed. `null` when the workout is a free one, or its program or day is
/// no longer known.
String? programDayName(
  Map<String, Program> programs,
  ProgramPosition? position,
) {
  if (position == null) return null;
  final program = programs[position.programId];
  if (program == null) return null;
  for (final day in program.days) {
    if (day.id != position.dayId) continue;
    final week = position.weekNumber;
    final renamed = week >= 1 && week <= program.weeks.length
        ? program.weeks[week - 1].dayNames[day.id]
        : null;
    return renamed ?? day.name;
  }
  return null;
}

/// What a workout is called in lists: the name of its program day, or the
/// name a free workout carries, which is mostly its routine's. `null` when
/// it has neither.
String? workoutTitle(Map<String, Program> programs, Workout workout) {
  final day = programDayName(programs, workout.position);
  if (day != null) return day;
  final name = workout.name?.trim() ?? '';
  return name.isEmpty ? null : name;
}
