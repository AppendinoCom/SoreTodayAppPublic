import { describe, expect, it } from 'vitest';
import { canonicalMuscle, exerciseShares, muscleShares, primaryReach } from './muscles.js';
import { setCredit } from './sets.js';

const set = (type: string, fields: Partial<Record<'reps' | 'seconds' | 'meters', number>>) => ({
  type,
  weight: null,
  weightText: null,
  reps: fields.reps ?? null,
  seconds: fields.seconds ?? null,
  meters: fields.meters ?? null,
});

describe('muscles as the app names them', () => {
  it('reads spelling variants as one muscle and keeps unknown names', () => {
    expect(canonicalMuscle(' side-delts ')).toBe('Side Delts');
    expect(canonicalMuscle('upper_back')).toBe('upper_back');
  });

  it('spreads regions, leaves cardio and unknown names out', () => {
    expect(muscleShares('legs')).toMatchObject({ Quads: 1, Calves: 0.5 });
    expect(muscleShares('Cardio')).toEqual({});
    expect(muscleShares('Upper Back')).toEqual({});
  });

  it('gives secondary muscles half and keeps the larger share', () => {
    expect(Object.fromEntries(exerciseShares(['Back', 'Lats'], ['Traps', 'Lats']))).toEqual({
      Lats: 1,
      'Mid Back': 1,
      Traps: 0.5,
      'Lower Back': 0.5,
    });
    expect([...primaryReach(['Shoulders'])]).toEqual(['Front Delts', 'Side Delts', 'Rear Delts']);
  });

  it('credits a set like the app: whole, half or nothing', () => {
    expect(setCredit(set('working', { reps: 8 }))).toBe(1);
    expect(setCredit(set('myoRep', { reps: 3 }))).toBe(0.5);
    expect(setCredit(set('warmup', { reps: 8 }))).toBe(0);
    expect(setCredit(set('working', { seconds: 600, meters: 2000 }))).toBe(0);
    expect(setCredit(set('cluster', { reps: 2 }))).toBe(1);
  });
});
