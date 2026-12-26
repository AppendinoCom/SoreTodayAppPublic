import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/plan-cycle.json' with { type: 'json' };
import { cycleDaysOf } from './days-per-week.js';

/** The cases the app and the web read too (`fixtures/plan-cycle.json`). */
describe('the days one week of a plan takes', () => {
  it.each(shared.cases)('$name', ({ program, cycle_days: days }) => {
    expect(cycleDaysOf(program)).toBe(days);
  });
});
