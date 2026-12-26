import { describe, expect, it } from 'vitest';
import { dayOfReadinessPlanKey, readinessPlanKey, readinessPlanOf } from './readiness-plan.js';

// Made-up values: no real lifter's health data in tests.
describe("the day's Readiness answer as the API reports it", () => {
  it('reads choice, level and auto and copies nothing else of the row', () => {
    const row = {
      level: 'lighter',
      choice: 'hold',
      band: 'low',
      score: 27,
      confidence: 'full',
      auto: true,
      at: '2026-12-15T07:42:00Z',
      restFirst: true,
      applied: true,
    };
    expect(readinessPlanOf(row)).toEqual({ choice: 'hold', level: 'lighter', auto: true });
    expect(readinessPlanOf({ level: 'hold', choice: 'asPlanned' })).toEqual({
      choice: 'asPlanned',
      level: 'hold',
      auto: false,
    });
  });

  it('answers null for a malformed row, never throwing', () => {
    for (const bad of [
      null,
      'lighter',
      42,
      ['lighter'],
      {},
      { choice: 'lighter' },
      { level: 'lighter' },
      { level: 'lighter', choice: 'skip' },
      { level: 'harder', choice: 'lighter' },
      { level: 7, choice: 'lighter' },
    ]) {
      expect(readinessPlanOf(bad)).toBeNull();
    }
  });

  it('names the row of a day and the day of a row', () => {
    expect(readinessPlanKey('2026-12-15')).toBe('readinessPlan.2026-12-15');
    expect(dayOfReadinessPlanKey('readinessPlan.2026-12-15')).toBe('2026-12-15');
    expect(dayOfReadinessPlanKey('readinessPlan.x')).toBeNull();
    expect(dayOfReadinessPlanKey('readinessChoices')).toBeNull();
  });
});
