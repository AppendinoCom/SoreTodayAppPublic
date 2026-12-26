import { describe, expect, it } from 'vitest';
import { planRange } from './plan-range.js';

describe('the days a read of the weekly plan covers', () => {
  it('is the week of the day, Monday to Sunday, without a range', () => {
    expect(planRange({ day: '2026-12-09' })).toEqual({
      ok: true,
      range: { from: '2026-12-07', to: '2026-12-13' },
    });
    expect(planRange({ day: '2026-12-13' })).toMatchObject({ range: { from: '2026-12-07' } });
    expect(planRange({ day: '2026-12-07' })).toMatchObject({ range: { to: '2026-12-13' } });
  });

  it('takes a range of up to 62 days as given', () => {
    expect(planRange({ day: '2026-12-09', from: '2026-12-01', to: '2027-01-31' })).toEqual({
      ok: true,
      range: { from: '2026-12-01', to: '2027-01-31' },
    });
    expect(planRange({ day: '2026-12-09', from: '2026-12-09', to: '2026-12-09' }).ok).toBe(true);
  });

  it('refuses half a range, a reversed one and one too long', () => {
    expect(planRange({ day: '2026-12-09', from: '2026-12-01' })).toEqual({
      ok: false,
      code: 'range_incomplete',
    });
    expect(planRange({ day: '2026-12-09', from: '2026-12-02', to: '2026-12-01' })).toEqual({
      ok: false,
      code: 'range_reversed',
    });
    expect(planRange({ day: '2026-12-09', from: '2026-12-01', to: '2027-02-01' })).toEqual({
      ok: false,
      code: 'range_too_long',
    });
  });
});
