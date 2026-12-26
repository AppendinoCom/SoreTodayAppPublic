import { describe, expect, it } from 'vitest';
import { wellnessRange } from './wellness-range.js';

const today = '2026-12-14';

describe('the days a read of wellness covers', () => {
  it('is the week that ends today without a day or a range', () => {
    expect(wellnessRange({ today })).toEqual({
      ok: true,
      range: { from: '2026-12-08', to: '2026-12-14' },
    });
  });

  it('is the one day asked for', () => {
    expect(wellnessRange({ today, day: '2026-12-01' })).toEqual({
      ok: true,
      range: { from: '2026-12-01', to: '2026-12-01' },
    });
  });

  it('takes a range of up to 186 days as given, the day left aside', () => {
    expect(wellnessRange({ today, day: '2026-01-01', from: '2026-06-12', to: today })).toEqual({
      ok: true,
      range: { from: '2026-06-12', to: today },
    });
  });

  it('refuses half a range, a reversed one and one longer than 186 days', () => {
    expect(wellnessRange({ today, from: '2026-12-01' })).toEqual({
      ok: false,
      code: 'range_incomplete',
    });
    expect(wellnessRange({ today, to: '2026-12-01' })).toMatchObject({ code: 'range_incomplete' });
    expect(wellnessRange({ today, from: '2026-12-02', to: '2026-12-01' })).toMatchObject({
      code: 'range_reversed',
    });
    expect(wellnessRange({ today, from: '2026-06-11', to: today })).toMatchObject({
      code: 'range_too_long',
    });
  });
});
