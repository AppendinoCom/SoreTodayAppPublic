import { describe, expect, it } from 'vitest';
import type { ProgramDocument } from '../editor/model';
import { easyWeekOf, workoutPosition, workoutTitle } from './workoutTitle';

const program = {
  id: 'p',
  name: 'Essentials',
  days: [
    { id: 'd1', name: 'Day 1: Full Body', slots: [] },
    { id: 'd2', name: 'Day 2: Upper Body', slots: [] },
  ],
  weeks: [{ dayNames: { d2: 'Day 2: Lower Body' } }, {}],
} as unknown as ProgramDocument;
const programs = new Map([['p', program]]);
const free = { program_id: null, week_number: null, day_id: null, name: null };

describe('workoutTitle', () => {
  it('names a program workout by its day, as the week renamed it', () => {
    expect(workoutTitle(programs, { ...free, program_id: 'p', week_number: 2, day_id: 'd2' })).toBe(
      'Day 2: Upper Body',
    );
    expect(workoutTitle(programs, { ...free, program_id: 'p', week_number: 1, day_id: 'd2' })).toBe(
      'Day 2: Lower Body',
    );
  });

  it('falls back to the workout name, then to Workout or Free workout', () => {
    expect(workoutTitle(programs, { ...free, name: ' Arms & Abs ' })).toBe('Arms & Abs');
    expect(workoutTitle(programs, free)).toBe('Free workout');
    expect(
      workoutTitle(new Map(), { ...free, program_id: 'gone', week_number: 1, day_id: 'd1' }),
    ).toBe('Workout');
  });

  it('places a program workout in its cycle and week', () => {
    expect(workoutPosition({ cycle: 1, week_number: 6 }, 'Week')).toBe('Cycle 1 · Week 6');
    expect(workoutPosition({ cycle: 1, week_number: 6 }, 'Cycle')).toBe('Run 1 · Cycle 6');
    expect(workoutPosition({ cycle: null, week_number: null }, 'Week')).toBeNull();
  });

  it('knows the easy week a workout was done in, marked or by its label', () => {
    const weeks = [{ kind: 'intro' }, {}, { label: 'Deload' }, { label: 'Deload', kind: 'normal' }];
    const eased = new Map([['p', { ...program, weeks } as unknown as ProgramDocument]]);
    const kinds = [1, 2, 3, 4, 5].map((week_number) =>
      easyWeekOf(eased, { program_id: 'p', week_number }),
    );
    expect(kinds).toEqual(['intro', null, 'deload', null, null]);
    expect(easyWeekOf(eased, { program_id: null, week_number: null })).toBeNull();
    expect(easyWeekOf(eased, { program_id: 'gone', week_number: 1 })).toBeNull();
  });
});
