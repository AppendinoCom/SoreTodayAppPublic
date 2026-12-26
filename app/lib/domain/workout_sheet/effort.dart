import '../model/planned_set.dart';
import '../workout_sheet.dart';

/// Whether the lifter is asked for reps in reserve on an exercise with
/// this plan: when the plan aims for an RIR on at least one set that is
/// not a warm-up. An exercise without a plan has no such set.
///
/// [setting] settles it whatever the plan says. It is where a choice of
/// how effort is tracked (none, RIR, RPE) and a switch on the exercise
/// come in; `null` leaves it to the plan.
bool tracksRir(Iterable<PlannedSet> planned, {bool? setting}) =>
    setting ??
    planned.any((set) => set.type != SetType.warmup && set.rir != null);

/// Whether a set of the exercise asks for RIR. A warm-up never does.
bool asksForRir(ExerciseSheet sheet, SetLine line, {bool? setting}) =>
    !line.isWarmup && tracksRir(sheet.slot?.sets ?? const [], setting: setting);

/// Whether any set of the exercise asks for RIR, so that its table of
/// sets needs a column for it.
bool hasRirColumn(ExerciseSheet sheet, {bool? setting}) =>
    sheet.lines.any((line) => asksForRir(sheet, line, setting: setting));
