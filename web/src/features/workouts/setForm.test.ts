import { describe, expect, it } from 'vitest';
import type { LoggedSet } from '../../api/types';
import { fromLocalInput } from '../../lib/format';
import { emptySetForm, formOfSet, setFieldsOf } from './setForm';

const set = (change: Partial<LoggedSet> = {}): LoggedSet =>
  ({
    ...{ id: 's', type: 'working', set_index: 0, logged_at: '2026-12-20T09:20:00.000000Z' },
    ...{ weight: 60, weight_text: null, reps: 8, seconds: null, meters: null, rir: 2 },
    ...{ rest_seconds_actual: null },
    ...change,
  }) as LoggedSet;

describe('the form of a set', () => {
  it('reads and types the weight in pounds and stores kilograms', () => {
    const units = { unit: 'lb', effort: 'rir' } as const;
    const form = formOfSet(set(), units);
    expect(form.weight).toBe('132.3');
    // Left alone it stays the very weight it was.
    expect(setFieldsOf(form, units, set()).weight).toBe(60);
    const typed = setFieldsOf({ ...form, weight: '135' }, units, set()).weight as number;
    expect(typed).toBeCloseTo(61.23504, 5);
    expect(formOfSet(set({ weight: typed }), units).weight).toBe('135');
    expect(setFieldsOf({ ...form, weight: ' ' }, units, set()).weight).toBeNull();
    const kilograms = { unit: 'kg', effort: 'rir' } as const;
    expect(setFieldsOf({ ...emptySetForm(), weight: '62.5' }, kilograms).weight).toBe(62.5);
  });

  it('dates a set added to a finished workout within it, not today', () => {
    const ended = '2026-12-20T10:00:00.000Z';
    expect(fromLocalInput(emptySetForm(ended).loggedAt)).toBe(ended);
    const now = fromLocalInput(emptySetForm(null).loggedAt);
    expect(Math.abs(Date.now() - Date.parse(now))).toBeLessThan(2 * 60_000);
  });

  it('reads and types effort on the scale of the lifter', () => {
    const units = { unit: 'kg', effort: 'rpe' } as const;
    const form = formOfSet(set(), units);
    expect(form.effort).toBe('8');
    expect(setFieldsOf({ ...form, effort: '9.5' }, units, set()).rir).toBe(0.5);
    expect(setFieldsOf({ ...form, effort: '' }, units, set()).rir).toBeNull();
    expect(setFieldsOf({ ...form, type: 'warmup' }, units, set()).rir).toBeNull();
  });

  it('leaves the effort logged before where it is not asked for', () => {
    const units = { unit: 'kg', effort: null } as const;
    expect(formOfSet(set(), units).effort).toBe('');
    expect(setFieldsOf(formOfSet(set(), units), units, set()).rir).toBe(2);
    expect(setFieldsOf(emptySetForm(), units).rir).toBeNull();
  });
});
