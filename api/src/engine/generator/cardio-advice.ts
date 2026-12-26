import { AS_USUAL, type Easing } from '../cardio/suggestion.js';
import { weekdayOf } from '../plan/week-plan.js';
import { ADVICE_REASONS, laterDay, type DayAdvice, type DayPlans } from './day-advice.js';
import type { TodayTraining } from './today.js';

/**
 * Whether cardio is still needed today (the app's `cardioAdvice` and `cardioTodayEntry`). Pinned
 * by `fixtures/cardio-today.json`.
 */

export const CARDIO_REASONS = [...ADVICE_REASONS, 'afterLifting', 'weekNeedsToday'] as const;

export interface CardioAdvice extends Omit<DayAdvice, 'reason'> {
  reason: (typeof CARDIO_REASONS)[number];
  /** More cardio today is easy only, and whether the day's Readiness alone says so. */
  easing: Easing;
}

export interface CardioNeeds extends DayPlans {
  /** Sessions the week still lacks; 0 once its days are planned. */
  sessionsLeft: number;
  /** The lifter wants a block after lifting and the week's target is not met. */
  afterLiftingDue: boolean;
  /** The day was answered *Go lighter*. */
  isLighter: boolean;
}

export function cardioAdvice(training: TodayTraining, needs: CardioNeeds): CardioAdvice {
  const { today, leftToday, upcoming, sessionsLeft, afterLiftingDue, isLighter } = needs;
  const isTired = training.cardio.some(({ isSession, isTiring }) => isSession && isTiring);
  const easing: Easing = {
    ...{ easyOnly: isTired || isLighter, forReadiness: isLighter && !isTired },
  };
  // Nothing tiring was done yet: only Readiness can make the day easy.
  const lighter: Easing = { easyOnly: isLighter, forReadiness: isLighter };
  const forToday = (reason: CardioAdvice['reason'], eased: Easing): CardioAdvice => ({
    ...{ day: today, reason, planned: null, continueId: null, easing: eased },
  });
  if (training.open?.isCardio === true)
    return { ...forToday('inProgress', AS_USUAL), continueId: training.open.id };
  if (leftToday > 0) return forToday('plannedToday', easing);
  const hasLifted = training.liftedIds.length > 0;
  const isCovered = training.cardio.some(({ countsAsCardio }) => countsAsCardio);
  if (!isCovered && !hasLifted) return forToday('nothingYet', lighter);
  if (!isCovered && afterLiftingDue) return forToday('afterLifting', lighter);
  // Never a second session for the week's sake: that one waits for the plan.
  const daysAfter = 7 - weekdayOf(today);
  if (!isCovered && sessionsLeft > daysAfter) return forToday('weekNeedsToday', easing);
  return {
    ...laterDay('cardio', today, upcoming, isCovered ? 'doneToday' : 'trainedToday'),
    easing,
  };
}
