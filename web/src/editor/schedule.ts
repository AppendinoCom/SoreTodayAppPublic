import type { ProgramDocument } from './model';

/** One day of the schedule: its weekday (1 Monday – 7 Sunday) and the program day, none for rest. */
export interface ScheduleEntry {
  weekday: number;
  day?: string;
}

/** The schedule, seven days a week; longer than a week for a program with more days than that. */
export const programSchedule = (program: ProgramDocument): ScheduleEntry[] =>
  (Array.isArray(program.schedule) ? program.schedule : []) as ScheduleEntry[];

/** The training days spread evenly over whole weeks, as the app sets a schedule out. */
export function withDefaultSchedule(program: ProgramDocument): ProgramDocument {
  const training = program.days.filter((day) => (day.slots ?? []).length > 0).map((day) => day.id);
  if (training.length === 0) return program;
  const length = Math.max(7, Math.ceil(training.length / 7) * 7);
  const at = new Map(
    training.map((id, index) => [Math.floor((index * length) / training.length), id]),
  );
  const schedule = Array.from({ length }, (_, index): ScheduleEntry => {
    const day = at.get(index);
    return { weekday: (index % 7) + 1, ...(day === undefined ? {} : { day }) };
  });
  return { ...program, schedule };
}

export function withoutSchedule(program: ProgramDocument): ProgramDocument {
  const next: ProgramDocument = { ...program };
  delete next.schedule;
  return next;
}

/** Puts a program day, or a rest with an empty id, on the schedule's entry at `index`. */
export function scheduleDay(
  program: ProgramDocument,
  index: number,
  dayId: string,
): ProgramDocument {
  const schedule = programSchedule(program).map((entry, at): ScheduleEntry => {
    if (at !== index) return entry;
    return { weekday: entry.weekday, ...(dayId === '' ? {} : { day: dayId }) };
  });
  return { ...program, schedule };
}
