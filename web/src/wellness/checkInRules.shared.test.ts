import { describe, expect, it } from 'vitest';
import shared from '../../../fixtures/check-in-rules.json' with { type: 'json' };
import type { CheckInAnswers } from '../api/types';
import { checkInProblems, needsConfirming } from './checkInRules';

/** The app's cases (`fixtures/check-in-rules.json`). */
describe('what a check-in may hold', () => {
  it.each(shared.cases)('$name', ({ answers, expected }) => {
    const given = answers as CheckInAnswers;
    expect({ problems: checkInProblems(given), confirm: needsConfirming(given) }).toEqual(expected);
  });
});
