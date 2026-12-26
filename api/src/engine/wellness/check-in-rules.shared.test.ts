import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/check-in-rules.json' with { type: 'json' };
import { checkInProblems, nightNeedsConfirming, type CheckInAnswers } from './check-in-rules.js';

/** The app's cases (`fixtures/check-in-rules.json`). */
describe('what a check-in may hold', () => {
  it.each(shared.cases)('$name', ({ answers, expected }) => {
    const given = answers as CheckInAnswers;
    expect({ problems: checkInProblems(given), confirm: nightNeedsConfirming(given) }).toEqual(
      expected,
    );
  });
});
