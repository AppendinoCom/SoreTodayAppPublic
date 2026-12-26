import { describe, expect, it } from 'vitest';
import { addStateOf, openPathOf } from './useAddToAccount';

describe('adding a shared plan', () => {
  const result = {
    programs: 1,
    routines: 0,
    folders: 0,
    exercises: 0,
    program_ids: ['p'],
    routine_ids: [],
    folder_ids: [],
    warnings: [],
  };

  it('asks to sign in first, tells a managed lifter, and names the client a coach adds for', () => {
    const base = { signedIn: true, coach: null, result: undefined, forClient: null };
    expect(addStateOf({ ...base, signedIn: false })).toEqual({ kind: 'signed_out' });
    expect(addStateOf({ ...base, coach: 'Demo Coach' })).toEqual({
      kind: 'managed',
      coach: 'Demo Coach',
    });
    expect(addStateOf({ ...base, forClient: 'Demo Client' })).toEqual({
      kind: 'ready',
      forClient: 'Demo Client',
    });
    expect(addStateOf({ ...base, result })).toEqual({ kind: 'added', result, forClient: null });
  });

  it('opens the program that was added, or the routines', () => {
    expect(openPathOf(result)).toBe('/workouts/programs/p');
    expect(openPathOf({ ...result, program_ids: [] })).toBe('/workouts/routines');
  });
});
