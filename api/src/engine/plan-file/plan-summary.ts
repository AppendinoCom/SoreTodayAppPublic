import type { JsonObject } from '../backup/backup-format.js';
import type { DayRange } from '../catalog/plan-offer.js';
import { daysPerWeekOf } from '../plan/days-per-week.js';
import type { PlanFile } from './plan-file.js';
import { programExerciseIds, routineExerciseIds } from './plan-of-backup.js';

/** What a list of shared plans shows of one: how big it is and what it trains. */
export interface PlanSummary {
  /** Program days, or routines. */
  days: number;
  /** How often a program trains; null for routines. Summaries stored before it have none. */
  days_per_week?: DayRange | null;
  /** Program weeks; 0 for routines. */
  weeks: number;
  /** Different exercises the days name (substitutes not counted). */
  exercises: number;
  /** The muscles most slots train first, most first; at most four. */
  muscles: string[];
}

const objects = (value: unknown): JsonObject[] =>
  Array.isArray(value)
    ? value.filter(
        (item): item is JsonObject =>
          item !== null && typeof item === 'object' && !Array.isArray(item),
      )
    : [];

/** The days of a plan: the program's days, or the routines. */
export function planDays(plan: PlanFile): JsonObject[] {
  const program = plan.programs?.[0]?.program;
  if (program !== undefined) return objects(program['days']);
  return (plan.routines ?? []).map((entry) => entry.routine);
}

/** Every exercise id the plan names, substitutes and week swaps included, each once. */
export function planExerciseIds(plan: PlanFile): string[] {
  const ids = [
    ...(plan.programs ?? []).flatMap((entry) => programExerciseIds(entry.program)),
    ...(plan.routines ?? []).flatMap((entry) => routineExerciseIds(entry.routine)),
  ];
  return [...new Set(ids)];
}

function slotExercises(day: JsonObject): string[] {
  return objects(day['slots']).flatMap((slot) =>
    typeof slot['exercise'] === 'string' ? [slot['exercise']] : [],
  );
}

/** Sums up a plan; `primaryMuscles` names what an exercise trains first (empty when unknown). */
export function summarizePlan(
  plan: PlanFile,
  primaryMuscles: (exerciseId: string) => readonly string[],
): PlanSummary {
  const days = planDays(plan);
  const slots = days.flatMap(slotExercises);
  const counts = new Map<string, number>();
  for (const id of slots) {
    for (const muscle of primaryMuscles(id)) counts.set(muscle, (counts.get(muscle) ?? 0) + 1);
  }
  const muscles = [...counts]
    .sort((a, b) => b[1] - a[1] || a[0].localeCompare(b[0]))
    .slice(0, 4)
    .map(([muscle]) => muscle);
  const program = plan.programs?.[0]?.program;
  return {
    days: days.length,
    days_per_week: program === undefined ? null : daysPerWeekOf(program),
    weeks: program === undefined ? 0 : objects(program['weeks']).length,
    exercises: new Set(slots).size,
    muscles,
  };
}
