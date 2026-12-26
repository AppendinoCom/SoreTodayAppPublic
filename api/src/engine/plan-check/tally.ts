import { isStrengthExercise, movementOf, type RankedExercise } from '../library/movement.js';
import { estimateDayMinutes } from '../plan/day-estimate.js';
import { plannedSetsOf, type PlannedSet } from '../plan/planned-sets.js';
import { repRangeOf } from '../plan/rep-target.js';
import { sumBy } from '../stats/log.js';
import { WHOLE_BACK } from '../stats/muscle-load.js';
import { exerciseShares } from '../stats/muscles.js';
import { perWeek, type CheckDay, type CheckWeek } from './check-week.js';
import { mostSetsFirst, type Cause, type RepBand } from './finding.js';

/** A week boiled down once for every check (`app/lib/domain/analysis/week_tally.dart`). */

/** An exercise as the checks read it. */
export interface CheckedExercise extends RankedExercise {
  secondary_muscles: readonly string[];
}
export type CheckedExercises = ReadonlyMap<string, CheckedExercise>;

/** How much of a planned set is work: one that continues the set before it counts half. */
const CREDIT: Readonly<Record<string, number>> = {
  warmup: 0,
  working: 1,
  drop: 0.5,
  partial: 0.5,
  hold: 0.5,
  myoRep: 0.5,
  extension: 0.5,
};

const isSaid = (value: unknown): boolean => value !== undefined && value !== null;

const creditOf = (set: PlannedSet): number =>
  isSaid(set['cardio']) || isSaid(set['meters']) ? 0 : (CREDIT[set.type] ?? 0);

/** How heavy a working set is; null when the plan gives no count (`AMRAP`, a time). */
function repBandOf(set: PlannedSet): RepBand | null {
  const reps = repRangeOf(set['reps']);
  if (reps === null) return null;
  const middle = (reps.min + reps.max) / 2;
  if (middle <= 5.5) return 'heavy';
  return middle <= 12.5 ? 'moderate' : 'light';
}

/** Muscle work is no cardio and no stretch; a plank held for time is. */
function countsAsMuscleWork(exercise: CheckedExercise, input: unknown): boolean {
  if (input === 'distance') return false;
  if (isStrengthExercise(exercise)) return true;
  return exercise.input_mode === 'time' && movementOf(exercise) === 'core';
}

/** One exercise of one day. */
export interface SlotTally {
  dayId: string;
  slotId: string;
  exerciseId: string;
  /** Null when nobody knows the exercise. */
  exercise: CheckedExercise | null;
  sets: PlannedSet[];
  /** Credited work sets in the session. */
  workSets: number;
  /** Its movement family; null when it is not classified. */
  family: string | null;
  /** The share of a set each muscle takes; empty for anything that is not muscle work. */
  shares: ReadonlyMap<string, number>;
  /** Of each working set with a rep count. */
  repBands: RepBand[];
}

export const isMuscleWork = (slot: SlotTally): boolean => slot.shares.size > 0;

/** Strength work that has no movement the checks could place. */
const isUnclassified = (slot: SlotTally): boolean =>
  slot.exercise === null || (isMuscleWork(slot) && slot.family === null);

export interface DayTally {
  day: CheckDay;
  slots: SlotTally[];
  workSets: number;
  minutes: number;
  /** Sets for each muscle in the session. */
  muscleSets: ReadonlyMap<string, number>;
}

export interface WeekTally {
  week: CheckWeek;
  /** What one of its days counts per seven days. */
  perWeek: number;
  days: DayTally[];
}

/** With the whole back: as much of a set as the lats or the mid back take, whichever is more. */
function sharesOf(exercise: CheckedExercise): Map<string, number> {
  const shares = exerciseShares(exercise.primary_muscles, exercise.secondary_muscles);
  const back = Math.max(shares.get('Lats') ?? 0, shares.get('Mid Back') ?? 0);
  if (back > 0) shares.set(WHOLE_BACK, back);
  return shares;
}

function tallySlot(
  dayId: string,
  slot: Record<string, unknown>,
  exercises: CheckedExercises,
): SlotTally {
  const exerciseId = String(slot['exercise'] ?? '');
  const exercise = exercises.get(exerciseId) ?? null;
  const input = slot['input'];
  const work = exercise !== null && countsAsMuscleWork(exercise, input) ? exercise : null;
  const family = exercise === null ? 'other' : movementOf(exercise);
  const sets = plannedSetsOf(slot);
  const countsReps = work !== null && input !== 'time' && input !== 'distance';
  return {
    dayId,
    slotId: String(slot['id'] ?? ''),
    ...{ exerciseId, exercise, sets },
    workSets: work === null ? 0 : sumBy(sets, creditOf),
    family: family === 'other' ? null : family,
    shares: work === null ? new Map() : sharesOf(work),
    repBands: countsReps
      ? sets.filter((set) => set.type === 'working').flatMap((set) => repBandOf(set) ?? [])
      : [],
  };
}

function tallyDay(day: CheckDay, exercises: CheckedExercises): DayTally {
  const slots = day.slots.map((slot) => tallySlot(day.id, slot, exercises));
  const muscleSets = new Map<string, number>();
  for (const { shares, workSets } of slots)
    for (const [muscle, share] of shares)
      muscleSets.set(muscle, (muscleSets.get(muscle) ?? 0) + workSets * share);
  const minutes = estimateDayMinutes(day.slots);
  return { day, slots, workSets: sumBy(slots, (slot) => slot.workSets), minutes, muscleSets };
}

export const tallyWeek = (week: CheckWeek, exercises: CheckedExercises): WeekTally => ({
  week,
  perWeek: perWeek(week),
  days: week.days.map((day) => tallyDay(day, exercises)),
});

export const slotsOfWeek = (tally: WeekTally): SlotTally[] => tally.days.flatMap((d) => d.slots);

export const setsOnDay = (day: DayTally, muscle: string): number => day.muscleSets.get(muscle) ?? 0;

/** Weekly sets of a muscle: its sets over the days, per seven days. */
export const weeklySets = (tally: WeekTally, muscle: string): number =>
  sumBy(tally.days, (day) => setsOnDay(day, muscle)) * tally.perWeek;

/** Every muscle with work in the week, the whole back among them. */
export const musclesOfWeek = (tally: WeekTally): string[] => [
  ...new Set(tally.days.flatMap((day) => [...day.muscleSets.keys()])),
];

/** An exercise as a cause, with `sets` of what it gives. */
export const causeOf = ({ dayId, slotId, exerciseId }: SlotTally, sets: number): Cause => ({
  dayId,
  slotId,
  exerciseId,
  sets,
});

/** What feeds a muscle in a week, per seven days, most first. */
export const causesOf = (tally: WeekTally, muscle: string): Cause[] =>
  mostSetsFirst(
    slotsOfWeek(tally).flatMap((slot) => {
      const sets = (slot.shares.get(muscle) ?? 0) * slot.workSets;
      return sets > 0 ? [causeOf(slot, sets * tally.perWeek)] : [];
    }),
  );

/**
 * What feeds a muscle on some of the days, each with its sets in the session: once, however often
 * the cycle holds the day.
 */
export function causesOnDays(tally: WeekTally, muscle: string, dayIds: readonly string[]): Cause[] {
  const seen = new Set<string>();
  return causesOf(tally, muscle)
    .filter(({ dayId, slotId }) => {
      const key = JSON.stringify([dayId, slotId]);
      if (!dayIds.includes(dayId) || seen.has(key)) return false;
      seen.add(key);
      return true;
    })
    .map((cause) => ({ ...cause, sets: cause.sets / tally.perWeek }));
}

/** Strength work the checks could not place, once per exercise. */
export function unclassified(tally: WeekTally): SlotTally[] {
  const seen = new Set<string>();
  return slotsOfWeek(tally).filter((slot) => {
    if (!isUnclassified(slot) || seen.has(slot.exerciseId)) return false;
    seen.add(slot.exerciseId);
    return true;
  });
}
