import { describe, expect, it } from 'vitest';
import shared from '../../../fixtures/plan-cycle.json';
import type { ProgramDocument } from './model';
import { cycleDaysOf, planUnitOf, runName } from './planUnit';

/** The cases the app and the API read too (`fixtures/plan-cycle.json`). */
describe('the days one week of a plan takes', () => {
  it.each(shared.cases)('$name', ({ program, cycle_days: days }) => {
    expect(cycleDaysOf(program as ProgramDocument)).toBe(days);
  });

  it('makes a cycle of the week, and a run of the cycle', () => {
    const [ten] = shared.cases;
    const unit = planUnitOf(ten?.program as ProgramDocument);
    expect([unit, runName(unit, 2)]).toEqual(['Cycle', 'Run 2']);
    expect(runName(planUnitOf(undefined), 2)).toBe('Cycle 2');
  });
});
