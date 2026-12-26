import '../../model/program.dart';
import '../../model/routine.dart';
import 'program_parts.dart';

/// A program made from nothing: days without exercises yet, and weeks only
/// when [weekCount] asks for them. With no weeks it is a plain set of
/// routines.
Program newProgram({
  required String id,
  required String name,
  required List<Routine> days,
  int weekCount = 0,
}) => Program(
  id: id,
  name: name.trim(),
  days: days,
  weeks: [for (var i = 0; i < weekCount; i++) const ProgramWeek()],
);

/// The same plan as another program of the lifter's own. Days and slots
/// keep their ids: they only have to be unique inside a program.
Program duplicateProgram(
  Program program, {
  required String id,
  required String name,
}) => withPlan(program, id: id, name: name.trim());
