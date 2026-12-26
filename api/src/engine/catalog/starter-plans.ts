import type { JsonRecord } from '../plan/program-day.js';
import type { CopiedRoutine } from './folder-copy.js';

/**
 * The small starter plans of `app/assets/templates/plans.json` as programs of the app's format
 * (`plan_templates.dart` of the app).
 */

export interface StarterRoutine {
  id: string;
  name: string;
  slots: readonly JsonRecord[];
}

export interface StarterDay {
  /** The starter routine the day is, when it has no slots of its own. */
  routine?: string | undefined;
  name?: string | undefined;
  slots: readonly JsonRecord[];
}

export interface StarterProgram {
  id: string;
  name: string;
  summary: string;
  days: readonly StarterDay[];
  /** The reps in reserve every working set of each week leaves. */
  weekRirs: readonly number[];
}

/** The version of the app's program format. */
const PROGRAM_SCHEMA = 3;

const records = (value: unknown): JsonRecord[] =>
  Array.isArray(value) ? (value as JsonRecord[]) : [];

/** The working sets of a slot with the effort of a week. */
const setsWithRir = (slot: JsonRecord, rir: number): JsonRecord[] =>
  records(slot['sets']).map((set) =>
    (set['type'] ?? 'working') === 'working' ? { ...set, rir } : set,
  );

/** The program of a starter program, under the plan's own id; `ownStarterProgram` makes the copy. */
export function starterProgram(
  plan: StarterProgram,
  routines: readonly StarterRoutine[],
): JsonRecord {
  const days = plan.days.map((day, dayIndex) => {
    const id = `d${dayIndex + 1}`;
    const routine = routines.find((each) => each.id === day.routine);
    const slots = (routine?.slots ?? day.slots).map((slot, index): JsonRecord => ({
      ...slot,
      id: `${id}.s${index + 1}`,
    }));
    return { id, name: day.name ?? routine?.name ?? id, slots, origin: plan.id };
  });
  const slots = days.flatMap((day) => day.slots);
  const weeks = plan.weekRirs.map((rir) => ({
    patches: Object.fromEntries(
      slots.map((slot) => [slot['id'], { sets: setsWithRir(slot, rir) }]),
    ),
  }));
  return {
    schema: PROGRAM_SCHEMA,
    id: plan.id,
    name: plan.name,
    shortDescription: plan.summary,
    days,
    ...(weeks.length > 0 && { weeks }),
  };
}

/** A single starter routine as a program of one day, so that it reads like the rest. */
export function starterRoutineProgram(routine: StarterRoutine, summary: string): JsonRecord {
  const slots = routine.slots.map((slot, index) => ({ ...slot, id: `s${index + 1}` }));
  return {
    schema: PROGRAM_SCHEMA,
    id: routine.id,
    name: routine.name,
    shortDescription: summary,
    days: [{ id: routine.id, name: routine.name, slots }],
  };
}

/** The lifter's own program made of a starter program. */
export const ownStarterProgram = (
  program: JsonRecord,
  newId: () => string,
): JsonRecord & { id: string; name: string } => ({
  ...program,
  id: `own.${newId()}`,
  name: String(program['name']),
});

/** The lifter's own routine made of a starter routine; its slots get new ids. */
export function ownStarterRoutine(program: JsonRecord, newId: () => string): CopiedRoutine {
  const [day] = records(program['days']);
  const id = newId();
  return {
    id,
    name: String(program['name']),
    slots: records(day?.['slots']).map((slot) => ({ ...slot, id: newId() })),
    origin: program['id'],
  };
}
