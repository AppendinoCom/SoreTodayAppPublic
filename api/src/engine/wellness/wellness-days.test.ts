import { describe, expect, it } from 'vitest';
import { joinWellnessDays } from './wellness-days.js';

// Made-up values: no real lifter's health data in tests.
const at = (minute: number) => `2026-12-14T07:${String(minute).padStart(2, '0')}:00.000000Z`;

describe('wellness days as the API answers them', () => {
  it('puts the signals, the snapshot and the check-in of a day together, newest first', () => {
    const days = [
      {
        day: '2026-12-13',
        document: { hrv: 41, nightHr: 55, scores: { algorithm: 1, sleep: 70, readiness: 60 } },
        updatedAt: at(1),
      },
      { day: '2026-12-14', document: { steps: 1200 }, updatedAt: at(2) },
    ];
    const checkIns = [
      { day: '2026-12-14', document: { soreness: 2, rested: 4, stress: 1 }, updatedAt: at(5) },
      { day: '2026-12-12', document: { soreness: 3, rested: 3, stress: 3 }, updatedAt: at(3) },
    ];
    expect(joinWellnessDays(days, checkIns)).toEqual([
      {
        day: '2026-12-14',
        values: { steps: 1200 },
        scores: null,
        check_in: { soreness: 2, rested: 4, stress: 1 },
        updated_at: at(5),
      },
      {
        day: '2026-12-13',
        values: { hrv: 41, nightHr: 55 },
        scores: { algorithm: 1, sleep: 70, readiness: 60 },
        check_in: null,
        updated_at: at(1),
      },
      {
        day: '2026-12-12',
        values: {},
        scores: null,
        check_in: { soreness: 3, rested: 3, stress: 3 },
        updated_at: at(3),
      },
    ]);
  });

  it('keeps the later write of a day and a check-in written before it', () => {
    const [day] = joinWellnessDays(
      [{ day: '2026-12-14', document: { scores: null }, updatedAt: at(9) }],
      [{ day: '2026-12-14', document: { soreness: 1, rested: 5, stress: 1 }, updatedAt: at(2) }],
    );
    expect(day).toMatchObject({ scores: null, values: {}, updated_at: at(9) });
  });

  it('joins an answer to its day, counts its write and makes no day of an answer alone', () => {
    const plan = { choice: 'lighter', level: 'lighter', auto: false } as const;
    const joined = joinWellnessDays(
      [{ day: '2026-12-14', document: { steps: 10 }, updatedAt: at(1) }],
      [],
      [
        { day: '2026-12-14', plan, updatedAt: at(4) },
        { day: '2026-12-10', plan, updatedAt: at(5) },
      ],
    );
    expect(joined).toEqual([
      {
        day: '2026-12-14',
        values: { steps: 10 },
        scores: null,
        check_in: null,
        plan,
        updated_at: at(4),
      },
    ]);
  });

  it('leaves plan out of a day without an answer', () => {
    const [day] = joinWellnessDays([{ day: '2026-12-14', document: {}, updatedAt: at(1) }], []);
    expect(day).not.toHaveProperty('plan');
  });
});
