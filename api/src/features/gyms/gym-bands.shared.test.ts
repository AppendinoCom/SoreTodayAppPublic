import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import type { BandedExercise } from '../../engine/bands/band-role.js';
import type { ChoiceValue } from '../../engine/bands/choice-scale.js';
import { slotScale } from '../../engine/bands/gym-bands.js';
import type { JsonRecord } from '../../engine/plan/program-day.js';

interface Case {
  name: string;
  exercise: BandedExercise;
  slot: JsonRecord;
  weights: unknown;
  choices: ChoiceValue[] | null;
}

const { cases } = JSON.parse(
  readFileSync(new URL('../../../../fixtures/gym-bands.json', import.meta.url), 'utf8'),
) as { cases: Case[] };

describe('the bands a set is picked from', () => {
  it.each(cases)('$name', ({ exercise, slot, weights, choices }) => {
    expect(slotScale(slot, exercise, weights)?.values ?? null).toEqual(choices);
  });
});
