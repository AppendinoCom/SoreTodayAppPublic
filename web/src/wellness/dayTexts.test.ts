import { describe, expect, it } from 'vitest';
import type { AgeDetails, ReadinessDetails, Workout } from '../api/types';
import { adviceLineOf, focusLineOf } from './adviceText';
import { factorInput, gapText, sumText } from './ageText';
import { energyAt, energyCaption, energyParts, energyTonight } from './energy';
import { markerCaption, markersOf, markerStanding } from './markers';
import { readinessParts, readinessSum, warningRows } from './readinessText';
import { olderDay, sharedDay } from './sharedDay';
import { bankLine, bankNightsOf, neededRows, sleepParts, sleepSum } from './sleepText';
import { loadRest, loadWords, planLine, sessionRows, targetLine, uncounted } from './strainText';

const scores = sharedDay.scores!;
const readiness = scores.readinessDetails!;
const sleep = scores.sleepDetails!;
const strain = scores.strain!;

describe('the line of advice', () => {
  const said = (details: Partial<ReadinessDetails>) => ({
    ...sharedDay,
    scores: { ...scores, readinessDetails: { ...readiness, ...details } },
  });

  it('is the one the phone names, with its session and the debt', () => {
    expect(adviceLineOf(sharedDay)).toBe(
      'Several signals are outside your normal range. An easy day may help.',
    );
    expect(adviceLineOf(said({ line: 'high', lineFor: 'Upper A' }))).toBe(
      'Readiness is high. A good day for Upper A.',
    );
    expect(adviceLineOf(said({ line: 'sleepDebt' }))).toBe(
      'You are 2 h 33 min short on sleep this week.',
    );
  });

  it('is never made up from a score alone', () => {
    expect(adviceLineOf(olderDay)).toBeNull();
    expect(adviceLineOf(said({ line: 'something new' }))).toBeNull();
    expect(adviceLineOf(said({ line: 'high', lineFor: null }))).toBeNull();
  });

  it('has the wording of the Wellness focus on its Home', () => {
    expect(focusLineOf(said({ line: 'sleepDebt' }), '22:50')).toBe(
      "You're short on sleep. Aim for bed by 22:50.",
    );
    expect(focusLineOf(said({ line: 'moderateFree' }), null)).toBeNull();
  });
});

describe('what Readiness is made of', () => {
  it('names each part with its share, value and points', () => {
    expect(
      readinessParts(readiness, sharedDay).map(({ name, weight, value }) => [name, weight, value]),
    ).toEqual([
      ['Heart rate variability', '36%', '59 ms SDNN · normal 56–66 ms'],
      ['Night heart rate', '16%', '53 bpm · normal 52–55 bpm'],
      ['Sleep', '28%', 'Sleep score 81 · Good'],
      ['Body', '20%', 'Check-in: rested 3, soreness 2, stress 3'],
    ]);
    expect(readinessSum(readiness)).toBe('62.4 – 8.0');
  });

  it('says which warnings took points off', () => {
    const [breathing, temperature] = warningRows(readiness);
    expect(breathing).toMatchObject({ title: 'Breathing 17.4 /min', points: 8 });
    expect(temperature?.points).toBe(0);
  });
});

describe('the night', () => {
  it('names the contributors with what they were measured as', () => {
    const rows = sleepParts(sleep, sharedDay);
    expect(rows.map(({ value }) => value)).toEqual([
      '6 h 42 min of 8 h 26 min needed',
      '93 % of your time in bed',
      '1 awakening',
      '58 min of 1 h 16 min',
      '1 h 24 min of 1 h 41 min',
      '21 %: 68 bpm by day, 53 at night',
      'Asleep at 23:14, 9 min before your usual 23:23',
    ]);
    expect(sleepSum(sleep)).toBe('17.7 + 13.9 + 10.0 + 9.5 + 10.4 + 10.0 + 9.3');
  });

  it('adds up what the next one needs', () => {
    expect(bankLine(sleep.bank)).toBe('2 h 33 min short over the last 7 nights');
    expect(neededRows(sleep).map(({ value }) => value)).toEqual([
      '8 h 00 min',
      '+ 9 min',
      '+ 38 min',
    ]);
  });

  it('has each night of the bank against the goal, newest on the right', () => {
    const nights = bankNightsOf(sleep, sharedDay.day);
    expect(nights.map(({ text }) => text)).toEqual([
      ...['−38', '−50', '−2', '−14', '−26', '−38', '−78'],
    ]);
    expect(nights[0]!.day).toBe('2026-12-08');
    expect(nights[6]).toMatchObject({ day: '2026-12-14', share: 1, opacity: 1 });
    expect(nights[0]!.opacity).toBeCloseTo(0.415);
  });

  it('leaves a night without data out and never fills the height with a few minutes', () => {
    const bankNights = [{ minutes: 12, weight: 1 }, { weight: 0.85 }, { minutes: 0, weight: 0.7 }];
    const nights = bankNightsOf({ ...sleep, bankNights }, sharedDay.day);
    expect(nights.map(({ text }) => text)).toEqual(['±0', '–', '+12']);
    expect(nights[2]!.share).toBeCloseTo(0.4);
    expect(bankNightsOf({ ...sleep, bankNights: null }, sharedDay.day)).toEqual([]);
  });
});

describe('Strain and the load', () => {
  const workout = (id: string, done: string | null) =>
    ({ id, name: 'Push', completed_at: done, started_at: '2026-12-14T11:00:00Z' }) as Workout;
  const names = { workout: () => 'Upper A', exercise: () => 'Run' };

  it('names the sessions behind the points and what the phone has not counted', () => {
    const log = [
      workout('workout-0', '2026-12-14T12:00:00Z'),
      workout('from-the-web', '2026-12-14T18:00:00Z'),
      workout('still-running', null),
    ];
    expect(sessionRows(strain, log, names).map(({ title, detail }) => [title, detail])).toEqual([
      ['Upper A', '5 hard sets × 3 · 1 easy set × 1.5'],
      [
        'Run',
        '1 min in zone 1 × 0.4 · 9 min in zone 2 × 0.6 · 7 min in zone 3 × 1.0 · 3 min in zone 4 × 1.6',
      ],
    ]);
    expect(uncounted(strain, log).map(({ id }) => id)).toEqual(['from-the-web']);
  });

  it('says the range of the day and where the plan leads', () => {
    expect(targetLine(strain, true)).toBe("Today's range 40–60");
    expect(targetLine(strain, false)).toBe("The day's range 40–60");
    expect(planLine(strain)).toEqual({
      text: "Plan: about 72 · above today's range",
      isAbove: true,
    });
  });

  it('says what the week is against the usual one', () => {
    expect(loadWords(scores.load!)).toMatchObject({ name: 'Steady', line: 'Holding your level.' });
    expect(loadRest(scores.load!)).toBe('points in 7 days · ×1.08 your usual week');
  });
});

describe('Energy', () => {
  const energy = scores.energy!;
  const after = (minutes: number) => new Date(Date.parse(energy.wokeAt) + minutes * 60_000);

  it('is read from the course of the day, not of another one', () => {
    expect(energyAt(energy, after(0))).toBe(24);
    expect(energyAt(energy, after(530))).toBe(22);
    expect(energyAt(energy, after(-5))).toBeNull();
    expect(energyAt(energy, after(26 * 60))).toBeNull();
  });

  it('is what its parts add up to, all day long', () => {
    for (const { after: minutes, value } of energy.course) {
      const parts = energyParts(energy, after(minutes));
      const sum = 54 - parts.reduce((taken, { points }) => taken + points, 0);
      expect(Math.min(100, Math.max(0, Math.round(sum)))).toBe(value);
    }
    expect(energyParts(energy, after(530)).map(({ name }) => name)).toEqual([
      ...['Training so far', 'Stress', 'Hours awake'],
    ]);
  });

  it('says what it will be at bedtime', () => {
    expect(energyTonight({ ...energy, tonight: null }, true)).toContain('at least 3 nights');
    expect(energyTonight({ ...energy, tonight: 12, tonightStrain: 61.4 }, true)).toMatch(
      /what is still planned: Strain 61, so 12\.$/,
    );
  });

  it('says what it starts at', () => {
    expect(energyCaption(energy, 54, true)).toMatch(
      /^Starts at Readiness 54\. By tonight: with the training done and any still planned/,
    );
  });
});

describe('the biomarkers', () => {
  it('come with the average and the normal range of the phone', () => {
    const { hrv, breathing, timeAsleep } = markersOf(sharedDay);
    expect(markerCaption('hrv', hrv!)).toBe('7-day 60 · normal 56–66');
    expect(markerStanding('breathing', breathing!)).toBe('Above your normal');
    expect(markerCaption('timeAsleep', timeAsleep!)).toBe('7-day 7 h 25 min · needed 8 h 26 min');
  });

  it('have no sign on a deviation that rounds to nothing', () => {
    const night = { value: 0.12, kind: 'deviation', low: -0.2, high: 0.2 };
    const captionOf = (average: number) => markerCaption('temperature', { ...night, average });
    expect(captionOf(-0.04)).toBe('7-day 0.0 · normal ±0.2');
    expect(captionOf(0.04)).toBe('7-day 0.0 · normal ±0.2');
    expect(captionOf(-0.06)).toBe('7-day −0.1 · normal ±0.2');
  });

  it('of an older app are what was measured, without a range', () => {
    const { hrv, breathing } = markersOf(olderDay);
    expect(hrv).toEqual({ value: 58.5, kind: 'sdnn' });
    expect(markerCaption('hrv', hrv!)).toBe('');
    expect(breathing).toBeUndefined();
  });
});

describe('the biological age', () => {
  const age: AgeDetails = scores.age!;

  it('is written out from the age and the years of each habit', () => {
    expect(gapText(age.estimate!, age.age!)).toBe('4.7 years under your age of 36');
    expect(sumText(age)).toBe('36 − 1.5 − 1.3 − 1.0 − 0.6 − 0.5 + 0.2');
    expect(factorInput(age.factors[0]!, 36)).toBe('210 min of training a week');
  });
});
