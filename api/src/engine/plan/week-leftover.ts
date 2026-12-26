import { localDay, localWeekStart, type LifterCalendar } from '../calendar/lifter-calendar.js';
import type { Position, RunProgress } from './run-position.js';

/**
 * A program week the lifter began in an earlier calendar week of theirs and did not finish, now
 * that a new calendar week has started (ADR 0007). The app is the reference
 * (`app/lib/domain/run/week_leftover.dart`, `leftover_behavior.dart`); both read
 * `fixtures/program-skip.json`.
 */
export interface WeekLeftover {
  weekNumber: number;
  /** The open training days of the week, in order. */
  days: Position[];
  /** The first open training day of a later week; null when skipping the rest ends the cycle. */
  nextWeekDay: Position | null;
}

export function weekLeftover(
  progress: RunProgress,
  now: string | Date,
  calendar: LifterCalendar,
): WeekLeftover | null {
  const next = progress.next;
  if (next === null) return null;
  const week = next.weekNumber;
  const begun = progress.workouts.find((w) => w.weekNumber === week)?.startedAt;
  if (begun === undefined) return null;
  const weekOf = (moment: string | Date) => localWeekStart(localDay(moment, calendar), calendar);
  if (weekOf(begun) >= weekOf(now)) return null;
  const days = progress.days.filter((d) => d.weekNumber === week && progress.isOpen(d));
  if (days.length === 0) return null;
  return {
    weekNumber: week,
    days,
    nextWeekDay: progress.days.find((d) => d.weekNumber > week && progress.isOpen(d)) ?? null,
  };
}

/** The situation a leftover answer concerns: `<program>:<cycle>:<week>`. */
export const leftoverKey = (programId: string, cycle: number, week: number) =>
  `${programId}:${cycle}:${week}`;

export const LEFTOVER_BEHAVIORS = ['ask', 'carry_on', 'next_week'] as const;
export type LeftoverBehavior = (typeof LEFTOVER_BEHAVIORS)[number];

/** The synced settings: what to do, and the last answer to the question. */
export const LEFTOVER_SETTINGS = {
  behavior: 'program.weekLeftover',
  answer: 'program.weekLeftoverAnswer',
} as const;

export interface LeftoverAnswer {
  key: string;
  answer: 'carry_on' | 'later';
  /** The lifter's calendar day of the answer. */
  day: string;
}

export function leftoverBehaviorOf(value: unknown): LeftoverBehavior {
  return LEFTOVER_BEHAVIORS.find((b) => b === value) ?? 'ask';
}

export function leftoverAnswerOf(value: unknown): LeftoverAnswer | null {
  if (typeof value !== 'object' || value === null) return null;
  const { key, answer, day } = value as Record<string, unknown>;
  if (typeof key !== 'string' || typeof day !== 'string') return null;
  if (answer !== 'carry_on' && answer !== 'later') return null;
  return { key, answer, day };
}

/** What Today does about a leftover: nothing, ask, say the week goes on, or skip its rest. */
export type LeftoverPrompt = 'none' | 'ask' | 'carried_on' | 'skip_rest';

export function leftoverPrompt(
  leftover: WeekLeftover | null,
  input: { key: string; behavior: LeftoverBehavior; answer: LeftoverAnswer | null; today: string },
): LeftoverPrompt {
  if (leftover === null) return 'none';
  const answered = input.answer?.key === input.key ? input.answer : null;
  if (answered?.answer === 'carry_on') return 'none';
  switch (input.behavior) {
    case 'ask':
      return answered?.day === input.today ? 'none' : 'ask';
    case 'carry_on':
      return 'carried_on';
    case 'next_week':
      return 'skip_rest';
  }
}
