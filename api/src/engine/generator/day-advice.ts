import { addDays } from '../plan/week-plan.js';
import { isSkipped, type PlanItem } from '../week-planner/item.js';
import type { TodayTraining } from './today.js';

/** The day a workout is suggested for (the app's `day_advice.dart`). */

/** Why a suggestion is for the day it is for. */
export const ADVICE_REASONS = [
  'inProgress',
  'nothingYet',
  'plannedToday',
  'doneToday',
  'trainedToday',
] as const;
export type AdviceReason = (typeof ADVICE_REASONS)[number];

export interface DayAdvice {
  day: string;
  reason: AdviceReason;
  /** The plan's item on a later day; null without a plan. */
  planned: PlanItem | null;
  /** The workout in progress. */
  continueId: string | null;
}

/** The next day of its kind in the plan after today, else tomorrow. */
export function laterDay<Reason extends string>(
  kind: PlanItem['kind'],
  today: string,
  upcoming: readonly PlanItem[],
  reason: Reason,
): Omit<DayAdvice, 'reason'> & { reason: Reason } {
  const next = upcoming
    .filter((item) => item.kind === kind && !isSkipped(item) && item.day > today)
    .filter(({ document }) => (document['workoutId'] ?? null) === null)
    .sort((a, b) => (a.day < b.day ? -1 : a.day > b.day ? 1 : 0));
  const planned = next[0] ?? null;
  return { day: planned?.day ?? addDays(today, 1), reason, planned, continueId: null };
}

export interface DayPlans {
  today: string;
  /** Items of today no workout matched yet. */
  leftToday: number;
  /** The plan's items after today. */
  upcoming: readonly PlanItem[];
}

/**
 * Lifting: today while the plan still has some or nothing covered the day; after lifting, or after
 * a cardio session that covers the day, the next lifting day of the plan or tomorrow.
 */
export function strengthAdvice(
  training: TodayTraining,
  { today, leftToday, upcoming }: DayPlans,
): DayAdvice {
  const forToday = (reason: AdviceReason, continueId: string | null = null): DayAdvice => ({
    ...{ day: today, reason, planned: null, continueId },
  });
  if (training.open !== null) return forToday('inProgress', training.open.id);
  if (leftToday > 0) return forToday('plannedToday');
  const hasLifted = training.liftedIds.length > 0;
  const isCovered = training.cardio.some((done) => !done.withLifting && done.coversCardio);
  if (!hasLifted && !isCovered) return forToday('nothingYet');
  return laterDay('strength', today, upcoming, hasLifted ? 'doneToday' : 'trainedToday');
}
