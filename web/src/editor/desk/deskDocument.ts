import { newId, type ProgramDocument, type RoutineDocument } from '../model';

/** A routine as the desk edits it: a program of one day without weeks. */
export const programOfRoutine = (routine: RoutineDocument): ProgramDocument => ({
  id: routine.id,
  name: routine.name,
  days: [routine],
});

export const routineOfProgram = (program: ProgramDocument): RoutineDocument =>
  program.days[0] ?? { id: newId(), name: program.name };
