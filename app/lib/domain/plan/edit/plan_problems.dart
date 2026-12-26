import '../../model/program.dart';
import '../../model/routine.dart';

/// What keeps an edited plan from being saved.
enum PlanProblem {
  programNameMissing,
  dayNameMissing,
  noDays,
  duplicateDayId,
  duplicateSlotId,

  /// The schedule names a day the program does not have.
  scheduleDayUnknown,
}

/// The problems of a day on its own: no name, or two slots under one id.
List<PlanProblem> problemsOfDay(Routine day) {
  final ids = [for (final slot in day.slots) slot.id];
  return [
    if (day.name.trim().isEmpty) PlanProblem.dayNameMissing,
    if (ids.toSet().length != ids.length) PlanProblem.duplicateSlotId,
  ];
}

/// The problems of a whole program, each named once. Slot ids have to be
/// unique across the program: the log and the weeks refer to a slot by its
/// id alone.
List<PlanProblem> problemsOfProgram(Program program) {
  final dayIds = [for (final day in program.days) day.id];
  final slotIds = [
    for (final day in program.days)
      for (final slot in day.slots) slot.id,
  ];
  final weekNames = [for (final week in program.weeks) ...week.dayNames.values];
  return [
    if (program.name.trim().isEmpty) PlanProblem.programNameMissing,
    if (program.days.isEmpty) PlanProblem.noDays,
    if (program.days.any((day) => day.name.trim().isEmpty) ||
        weekNames.any((name) => name.trim().isEmpty))
      PlanProblem.dayNameMissing,
    if (dayIds.toSet().length != dayIds.length) PlanProblem.duplicateDayId,
    if (slotIds.toSet().length != slotIds.length) PlanProblem.duplicateSlotId,
    if (program.schedule.any(
      (entry) => entry.dayId != null && !dayIds.contains(entry.dayId),
    ))
      PlanProblem.scheduleDayUnknown,
  ];
}
