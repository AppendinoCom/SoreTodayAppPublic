import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/readiness-offer.json' with { type: 'json' };
import {
  CHOICES,
  choiceOnItsOwn,
  dayLevelOf,
  dayOffer,
  type OfferInput,
} from './readiness-offer.js';

/** What the phone sent of the morning a case names. */
function levelOn(name: string) {
  const day = shared.days.find((each) => each.name === name);
  if (day === undefined) throw new Error(`No day ${name}`);
  const isScored = day.expected.confidence !== 'noScore';
  return dayLevelOf({ ...(isScored && { readiness: 30 }), readinessDetails: day.expected });
}

/** The app's cases (`fixtures/readiness-offer.json`). */
describe('what today’s Readiness asks', () => {
  it.each(shared.cases)('$name', ({ day, planned, adjusts, started, answer, expected }) => {
    const given = answer as OfferInput['answer'];
    const { offer, stands, canChange } = dayOffer({
      ...{ ...levelOn(day), planned, adjusts, started, answer: given },
    });
    const choices = offer === null ? [] : CHOICES[offer];
    expect({ offer, choices, stands, canChange }).toEqual(expected);
  });

  it.each(shared.onItsOwn)('on its own: $name', ({ day, workout, expected, ...settings }) => {
    expect(choiceOnItsOwn(levelOn(day), workout, settings)).toBe(expected);
  });

  it('asks nothing of a day the phone sent no level of', () => {
    expect(dayLevelOf(null)).toMatchObject({ level: 'asPlanned', confidence: 'noScore' });
    expect(dayLevelOf({ readiness: 20 })).toMatchObject({ level: 'asPlanned' });
  });
});
