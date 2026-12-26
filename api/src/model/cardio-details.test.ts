import { describe, expect, it } from 'vitest';
import { loggedSetData } from './rows.js';

const set = (cardio: unknown) =>
  loggedSetData.safeParse({
    workout_exercise_id: 'we1',
    type: 'working',
    set_index: 0,
    seconds: 1800,
    meters: 1000,
    cardio,
    logged_at: '2026-12-05T12:00:00.000Z',
  });

describe('the cardio details of a set', () => {
  it('keep a swim, a climb and an effort', () => {
    const cardio = { pool: 25, laps: 40, stroke: 'freestyle', effort: 6, elev: 350, hr: 140 };
    expect(set(cardio).data?.cardio).toEqual(cardio);
  });

  it('still take what an older app sends', () => {
    const cardio = { incline: 1, level: 6, cadence: 170, hr: 152, kcal: 300 };
    expect(set(cardio).data?.cardio).toEqual(cardio);
    expect(set(null).data?.cardio).toBeNull();
  });

  it('keep the splits of a GPS-recorded run, never a route', () => {
    const cardio = { elev: 42, splits: [301, 296, 152], splitM: 1000 };
    expect(set(cardio).data?.cardio).toEqual(cardio);
    expect(set({ route: [[47.5, 19]] }).data?.cardio).toEqual({});
    expect(set({ splits: [-1] }).success).toBe(false);
  });

  it('keep the time in heart-rate zones and the highest rate a watch measured', () => {
    const cardio = { hr: 148, hrMax: 176, zones: [60, 900, 300, 120, 0] };
    expect(set(cardio).data?.cardio).toEqual(cardio);
    expect(set({ zones: [60, 900] }).success).toBe(false);
    expect(set({ hrMax: 300 }).success).toBe(false);
  });

  it('refuse an effort off the 1 to 10 scale or an unknown stroke', () => {
    expect(set({ effort: 11 }).success).toBe(false);
    expect(set({ stroke: 'doggy' }).success).toBe(false);
  });
});
