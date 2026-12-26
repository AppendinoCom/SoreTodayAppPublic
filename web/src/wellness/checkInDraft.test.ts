import { describe, expect, it } from 'vitest';
import type { WellnessDay } from '../api/types';
import {
  answersOf,
  askText,
  confirmText,
  draftOf,
  questionsOf,
  skippedDays,
  skippedWith,
  withoutNight,
} from './checkInDraft';

const stored = {
  ...{ soreness: 2, rested: 4, stress: 1, answeredAt: '2026-12-22T06:00:00.000Z' },
  ...{ bedtime: '23:05', wakeTime: '06:50', sleepQuality: 4, restingHr: 47, hrv: 61.2 },
};

const dayWith = (values: object, check_in: WellnessDay['check_in'] = null) =>
  ({ day: '2026-12-22', values, scores: null, check_in, updated_at: '' }) as WellnessDay;

describe('the draft of a check-in', () => {
  it('sends stored answers as they are, without the time they were given', () => {
    const { answeredAt, ...answers } = stored;
    expect(answeredAt).toBeDefined();
    expect(answersOf(draftOf(stored))).toEqual(answers);
  });

  it('is not ready until the three are answered', () => {
    const empty = draftOf(null);
    expect(answersOf(empty)).toBeNull();
    expect(answersOf({ ...empty, soreness: 1, rested: 3 })).toBeNull();
    const three = { ...empty, soreness: 1, rested: 3, stress: 2 };
    expect(answersOf(three)).toEqual({ soreness: 1, rested: 3, stress: 2 });
    // A night needs both times and how well it was slept.
    expect(answersOf({ ...three, bedtime: '23:00' })).toBeNull();
    expect(answersOf({ ...three, bedtime: '23:00', wakeTime: '07:00' })).toBeNull();
  });

  it('takes a comma for a decimal point, and no words for numbers', () => {
    const typed = (hrv: string) => answersOf({ ...draftOf(stored), hrv });
    expect(typed('58,4')).toMatchObject({ hrv: 58.4 });
    expect(typed('')).not.toHaveProperty('hrv');
    expect(typed('high')).toBeNull();
    expect(typed('4')).toBeNull();
    expect(answersOf({ ...draftOf(stored), restingHr: '47.5' })).toBeNull();
  });

  it('clears the night alone', () => {
    const cleared = answersOf(withoutNight(draftOf(stored)));
    expect(cleared).toEqual({ soreness: 2, rested: 4, stress: 1, restingHr: 47, hrv: 61.2 });
  });
});

describe('what is asked', () => {
  it('asks only for what the phone does not have', () => {
    expect(questionsOf(undefined)).toEqual({ night: true, restingHr: true, hrv: true });
    const watch = { sleep: { asleepMinutes: 420 }, nightHr: 52, hrv: 60 };
    expect(questionsOf(dayWith(watch))).toEqual({ night: false, restingHr: false, hrv: false });
    // What was logged before the night came in stays to change.
    expect(questionsOf(dayWith(watch, stored)).night).toBe(true);
  });

  it('names a past morning and says what is odd about a night', () => {
    expect(askText('2026-12-22', '2026-12-22')).toBe('How do you feel this morning?');
    expect(askText('2026-12-21', '2026-12-22')).toBe('How did you feel on Monday morning?');
    expect(confirmText({ ...stored, bedtime: '06:15', wakeTime: '07:00' })).toBe(
      '06:15 to 07:00 is 45 min of sleep. Under an hour is rare: check the wake time.',
    );
    expect(confirmText({ ...stored, bedtime: '16:00', wakeTime: '07:00' })).toBe(
      '16:00 to 07:00 is 15 h 00 min of sleep. Over 14 hours is rare: check the bedtime.',
    );
  });

  it('keeps the last days put away, each once', () => {
    expect(skippedDays('x')).toEqual([]);
    expect(skippedWith(['2026-12-21', '2026-12-20'], '2026-12-21')).toEqual([
      '2026-12-20',
      '2026-12-21',
    ]);
    const month = Array.from({ length: 31 }, (_, i) => `2026-11-${String(i + 1).padStart(2, '0')}`);
    expect(skippedWith(month, '2026-12-22')).toHaveLength(31);
    expect(skippedWith(month, '2026-12-22').at(-1)).toBe('2026-12-22');
  });
});
