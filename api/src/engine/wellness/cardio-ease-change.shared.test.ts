import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/cardio-ease-change.json' with { type: 'json' };
import type { JsonRecord } from '../plan/program-day.js';
import { cardioEaseChangeOf, type CardioEaseChange } from './cardio-ease-change.js';
import type { Patches } from './readiness-undo.js';

interface Case {
  name: string;
  slots: JsonRecord[];
  cardio: Patches;
  expected: CardioEaseChange | null;
}

/** The app's cases (`fixtures/cardio-ease-change.json`). */
describe('what easing for Readiness changed in the cardio', () => {
  it.each(shared.cases as unknown as Case[])('$name', ({ slots, cardio, expected }) => {
    expect(cardioEaseChangeOf(cardio, slots)).toEqual(expected);
  });
});
