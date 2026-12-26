import 'dart:math' as math;

import '../model/planned_set.dart';
import '../model/program.dart';
import '../program_resolver.dart';
import 'tip_history.dart';

/// What the program says about the week a slot is trained in: its kind,
/// and the target of the week before, for a week whose kind was never set.
class WeekEffort {
  const WeekEffort({
    this.previousRir,
    this.kind = WeekKind.normal,
    this.isKindSet = false,
    this.storedRirs = const [],
  });

  /// Outside a program, and in its first week: nothing to compare with.
  static const none = WeekEffort();

  /// The highest target RIR of the slot's working sets in the week before;
  /// `null` in the first week, when the slot is not in that week, or when
  /// that week sets it no RIR.
  final num? previousRir;

  /// What the week is for (see `ProgramWeek.kind`).
  final WeekKind kind;

  /// The lifter chose the [kind], or the week's label names it. When not,
  /// a week that is lighter than the one before still reads as a deload.
  final bool isKindSet;

  /// The target RIR of each of the slot's working sets this week as the
  /// plan stores them, given when the workout hides effort (its sets then
  /// carry none): a week still reads as a deload by its stored targets,
  /// and each set of it still goes lighter by its own.
  final List<num?> storedRirs;

  /// This [WeekEffort] with [storedRirs].
  WeekEffort withStoredRirs(List<num?> rirs) => WeekEffort(
    previousRir: previousRir,
    kind: kind,
    isKindSet: isKindSet,
    storedRirs: rirs,
  );
}

/// The highest target RIR of the working sets of [plan]; `null` when none
/// has one.
num? highestWorkingRir(Iterable<PlannedSet> plan) {
  num? highest;
  for (final set in plan) {
    final rir = set.rir;
    if (set.type != SetType.working || rir == null) continue;
    highest = highest == null ? rir : math.max(highest, rir);
  }
  return highest;
}

/// Whether a slot whose working sets aim for at most [maxRir] is trained
/// as a deload in its [week]: the week is marked one, or, in a week whose
/// kind was never set, the target is light (RIR [deloadRir] or more) and
/// easier than the week before. That guess only stands in for a missing
/// kind; a week marked normal or intro is never a deload, and the first
/// week of a program, or a workout outside one, is never guessed one.
bool isDeloadWeek(num maxRir, WeekEffort week) {
  if (week.kind == WeekKind.deload) return true;
  if (week.isKindSet || maxRir < deloadRir) return false;
  final previous = week.previousRir;
  return previous != null && maxRir > previous;
}

/// The [WeekEffort] of slot [slotId] of day [dayId] in week [weekNumber] of
/// [program], from the program as written.
WeekEffort weekEffortOf(
  Program program, {
  required int weekNumber,
  required String dayId,
  required String slotId,
}) {
  final weeks = program.weeks;
  final week = weekNumber >= 1 && weekNumber <= weeks.length
      ? weeks[weekNumber - 1]
      : const ProgramWeek();
  final kind = week.kind;
  final isSet = week.chosenKind != null || kind != WeekKind.normal;
  if (weekNumber <= 1 ||
      weekNumber > weeks.length ||
      !program.days.any((day) => day.id == dayId)) {
    return WeekEffort(kind: kind, isKindSet: isSet);
  }
  final before = resolveProgramDay(program, weekNumber - 1, dayId);
  final slot = before.slots.where((slot) => slot.id == slotId).firstOrNull;
  return WeekEffort(
    previousRir: slot == null ? null : highestWorkingRir(slot.sets),
    kind: kind,
    isKindSet: isSet,
  );
}

/// Whether week [weekNumber] of [program] reads as a deload although its
/// kind was never set: some slot's working sets are light (RIR [deloadRir]
/// or more) and lighter than the week before. Only a hint to mark it.
bool looksLikeDeload(Program program, int weekNumber) {
  if (weekNumber < 2 || weekNumber > program.weeks.length) return false;
  final week = program.weeks[weekNumber - 1];
  if (week.chosenKind != null || week.kind != WeekKind.normal) return false;
  for (final day in program.days) {
    for (final slot in resolveProgramDay(program, weekNumber, day.id).slots) {
      final rir = highestWorkingRir(slot.sets);
      if (rir == null) continue;
      final effort = weekEffortOf(
        program,
        weekNumber: weekNumber,
        dayId: day.id,
        slotId: slot.id,
      );
      if (isDeloadWeek(rir, effort)) return true;
    }
  }
  return false;
}
