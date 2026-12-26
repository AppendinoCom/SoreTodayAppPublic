import { estimateDayMinutes } from '../plan/day-estimate.js';
import { isCardioPart, plannedSetsOf, workSetsOf, type PlannedSet } from '../plan/planned-sets.js';
import { programDays, resolveProgramDay, weekCount, type JsonRecord } from '../plan/program-day.js';
import { programWeekKind, type WeekKind } from '../plan/week-kind.js';
import type { SetFacts } from './sets.js';
import { volumeOf, type MuscleVolume } from './weekly-volume.js';

/** The muscles of the exercises a plan uses. */
export type MusclesOf = (exerciseId: string) => { primary: string[]; secondary: string[] };

export interface PlanDayVolume {
  dayId: string;
  exercises: number;
  /** Every set but warm-ups and the parts of a cardio session. */
  workSets: number;
  /** Roughly how long the day takes; 0 for a rest day. */
  minutes: number;
}

/** A muscle that gets far fewer sets than the program usually gives it. */
export interface VolumeDrop {
  muscle: string;
  sets: number;
  /** What the normal weeks before gave it on average. */
  usual: number;
}

export interface PlanWeekVolume {
  weekNumber: number;
  kind: WeekKind;
  workSets: number;
  muscles: MuscleVolume[];
  days: PlanDayVolume[];
  /** Never in an intro or deload week: those are light on purpose. */
  drops: VolumeDrop[];
}

/** A muscle worth telling about has at least this many sets in a usual week… */
const WORTH_TELLING = 4;
/** …and falls at least to this share of them. */
const FALLS_TO = 0.6;

/**
 * A planned set as the statistics see it once it is done as planned: a set of an exercise logged by
 * distance covers one, any other has its repetitions.
 */
const doneAsPlanned = (set: PlannedSet, byDistance: boolean): SetFacts => ({
  type: set.type,
  weight: null,
  weightText: null,
  reps: byDistance ? null : 1,
  seconds: null,
  meters: byDistance ? 1 : null,
});

function dayVolume(dayId: string, slots: readonly JsonRecord[]): PlanDayVolume {
  return {
    dayId,
    exercises: slots.length,
    workSets: slots.flatMap(workSetsOf).length,
    minutes: estimateDayMinutes(slots),
  };
}

function dropsOf(week: PlanWeekVolume, before: readonly PlanWeekVolume[]): VolumeDrop[] {
  const usualWeeks = before.filter((other) => other.kind === 'normal');
  if (week.kind !== 'normal' || usualWeeks.length === 0) return [];
  const setsIn = (other: PlanWeekVolume, muscle: string) =>
    other.muscles.find((entry) => entry.muscle === muscle)?.sets ?? 0;
  const muscles = new Set(usualWeeks.flatMap((other) => other.muscles.map((m) => m.muscle)));
  return [...muscles]
    .map((muscle) => ({
      muscle,
      sets: setsIn(week, muscle),
      usual: usualWeeks.reduce((sum, other) => sum + setsIn(other, muscle), 0) / usualWeeks.length,
    }))
    .filter(({ sets, usual }) => usual >= WORTH_TELLING && sets <= usual * FALLS_TO)
    .sort((a, b) => a.sets / a.usual - b.sets / b.usual || a.muscle.localeCompare(b.muscle));
}

/**
 * What every week of a program asks for: sets per muscle by the rule of the weekly volume
 * (`weeklyVolume`), so the plan and the log speak the same numbers, and how long each day takes.
 */
export function planVolume(program: JsonRecord, musclesOf: MusclesOf): PlanWeekVolume[] {
  const weeks: PlanWeekVolume[] = [];
  for (let weekNumber = 1; weekNumber <= weekCount(program); weekNumber += 1) {
    const days = programDays(program).map((day) => {
      const dayId = String(day['id']);
      return { dayId, slots: resolveProgramDay(program, weekNumber, dayId)?.slots ?? [] };
    });
    const { workSets, muscles } = volumeOf(
      days.flatMap(({ slots }) =>
        slots.map((slot) => {
          const { primary, secondary } = musclesOf(String(slot['exercise'] ?? ''));
          const byDistance = slot['input'] === 'distance';
          return {
            primaryMuscles: primary,
            secondaryMuscles: secondary,
            sets: plannedSetsOf(slot)
              .filter((set) => !isCardioPart(set))
              .map((set) => doneAsPlanned(set, byDistance)),
          };
        }),
      ),
    );
    const week: PlanWeekVolume = {
      weekNumber,
      kind: programWeekKind(program, weekNumber),
      workSets,
      muscles,
      days: days.map(({ dayId, slots }) => dayVolume(dayId, slots)),
      drops: [],
    };
    week.drops = dropsOf(week, weeks);
    weeks.push(week);
  }
  return weeks;
}

/** The ids of every exercise a program names, week changes included. */
export function exercisesOfPlan(program: JsonRecord): string[] {
  const ids = new Set<string>();
  for (let week = 1; week <= weekCount(program); week += 1)
    for (const day of programDays(program))
      for (const slot of resolveProgramDay(program, week, String(day['id']))?.slots ?? [])
        if (typeof slot['exercise'] === 'string') ids.add(slot['exercise']);
  return [...ids];
}
