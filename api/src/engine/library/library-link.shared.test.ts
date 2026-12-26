import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/library-link.json' with { type: 'json' };
import { isPaired, pairedWith, unpairedFrom } from './library-link.js';

describe('pairing with the library, as the app does it', () => {
  it.each(shared.cases)('$name', ({ exercise, twin, paired, unpaired }) => {
    expect(pairedWith(exercise, twin)).toEqual(paired);
    expect(unpairedFrom(paired, twin)).toEqual(unpaired);
  });

  it('knows a pairing taken back from one', () => {
    expect([null, '-', '0025'].map((library_id) => isPaired({ library_id }))).toEqual([
      false,
      false,
      true,
    ]);
  });
});
