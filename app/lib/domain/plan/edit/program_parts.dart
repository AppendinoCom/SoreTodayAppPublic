import '../../model/program.dart';
import '../../model/routine.dart';

/// A field of a copy that may be set to nothing: `Changed(null)` clears
/// it, leaving the argument out keeps it.
class Changed<T> {
  const Changed(this.value);

  final T? value;
}

/// The program with some of its parts replaced.
Program withPlan(
  Program program, {
  String? id,
  String? name,
  Changed<String>? shortDescription,
  Changed<String>? description,
  List<Routine>? days,
  List<ProgramWeek>? weeks,
  List<ScheduleEntry>? schedule,
}) => Program(
  id: id ?? program.id,
  name: name ?? program.name,
  version: program.version,
  shortDescription: shortDescription == null
      ? program.shortDescription
      : shortDescription.value,
  description: description == null ? program.description : description.value,
  techniques: program.techniques,
  exercises: program.exercises,
  days: days ?? program.days,
  weeks: weeks ?? program.weeks,
  schedule: schedule ?? program.schedule,
  effort: program.effort,
);

/// The week with some of its parts replaced.
ProgramWeek weekWith(
  ProgramWeek week, {
  Changed<String>? label,
  Changed<String>? note,
  Map<String, String>? dayNames,
  Map<String, List<String>>? order,
  Map<String, Map<String, Object?>>? patches,
  Changed<WeekKind>? kind,
}) => ProgramWeek(
  kind: kind == null ? week.chosenKind : kind.value,
  label: label == null ? week.label : label.value,
  note: note == null ? week.note : note.value,
  dayNames: dayNames ?? week.dayNames,
  order: order ?? week.order,
  patches: patches ?? week.patches,
);

/// How many weeks a program runs over; one without weeks is one week
/// repeated.
int weekCountOf(Program program) =>
    program.weeks.isEmpty ? 1 : program.weeks.length;
