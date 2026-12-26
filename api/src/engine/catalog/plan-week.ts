import {
  isRecord,
  programDays,
  resolveRunDay,
  type JsonRecord,
  type ResolvedDay,
  type SlotChangeRef,
} from '../plan/program-day.js';
import { weekKindOf, type WeekKind } from '../plan/week-kind.js';

/** A ready-made plan read week by week, so that nobody has to take in all of it at once. */

export interface PlanWeek {
  number: number;
  label: string | null;
  note: string | null;
  kind: WeekKind;
}

/** A day as the week has it; one without slots is a day of rest. */
export interface PlanDay extends ResolvedDay {
  note?: string;
}

const records = (value: unknown): JsonRecord[] =>
  Array.isArray(value) ? value.filter(isRecord) : [];
const textOrNull = (value: unknown): string | null => (typeof value === 'string' ? value : null);

/** The weeks of a plan; one without weeks has the one that repeats. */
export function planWeeks(program: JsonRecord): PlanWeek[] {
  const weeks = records(program['weeks']);
  return (weeks.length === 0 ? [{}] : weeks).map((week: JsonRecord, index) => ({
    number: index + 1,
    label: textOrNull(week['label']),
    note: textOrNull(week['note']),
    kind: weekKindOf(week),
  }));
}

/** The names a plan has for its ways of doing sets. */
export interface PlanTechnique {
  id: string;
  name: string;
  description: string | null;
}

export const planTechniques = (program: JsonRecord): PlanTechnique[] =>
  records(program['techniques']).map((technique) => ({
    id: String(technique['id']),
    name: String(technique['name']),
    description: textOrNull(technique['description']),
  }));

/** What the lifter changed in a program, and the run its days are read for. */
export interface RunChanges {
  changes: readonly SlotChangeRef[];
  cycle: number;
}

/**
 * The days of a week, with what the lifter changed on top where there is a run; those that belong
 * to other weeks only are left out.
 */
export function planDays(
  program: JsonRecord,
  weekNumber: number,
  { changes, cycle }: RunChanges = { changes: [], cycle: 1 },
): PlanDay[] {
  return programDays(program).flatMap((day) => {
    const planned = resolveRunDay(program, changes, {
      cycle,
      weekNumber,
      dayId: String(day['id']),
    });
    const isElsewhere = records(day['slots']).length > 0 && planned?.slots.length === 0;
    if (planned === null || isElsewhere) return [];
    return [{ ...planned, ...(typeof day['note'] === 'string' && { note: day['note'] }) }];
  });
}

/**
 * The exercises of some days, each once; after them those they offer instead and those whose
 * maximum their percentages count from.
 */
export function exerciseIdsOf(
  days: readonly PlanDay[],
  substitutesOf: (exerciseId: string) => readonly string[],
): string[] {
  const slots = days.flatMap((day) => day.slots);
  const planned = slots.flatMap(({ exercise }) => (typeof exercise === 'string' ? exercise : []));
  const offered = slots.flatMap(({ exercise, subs }) =>
    Array.isArray(subs) ? (subs as string[]) : substitutesOf(String(exercise)),
  );
  const maxes = slots.flatMap(({ percentOf }) => (typeof percentOf === 'string' ? percentOf : []));
  return [...new Set([...planned, ...offered, ...maxes])];
}
