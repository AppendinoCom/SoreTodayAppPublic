import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/plate-loading.json';
import type { Gym } from '../../api/types';
import { breakDown, loadingOf, PlateLoading, platesAt } from './plateLoading';
import { DEFAULT_PLATES } from '../../prefs/appPrefs';

/** The cases the app reads too (`fixtures/plate-loading.json`). */
describe('the plates of a weight', () => {
  it.each(shared.loads)('$name', ({ bar, plates, sides, weight, atOrBelow, atOrAbove, side }) => {
    const loading = new PlateLoading({ bar, plates, sides });
    const loaded = loading.atOrBelow(weight);
    expect(loaded).toBe(atOrBelow);
    expect(loading.atOrAbove(weight)).toBe(atOrAbove);
    const found = loaded === null ? [] : loading.platesFor(loaded);
    expect(found.map(({ plate, count }) => [plate, count])).toEqual(side);
  });
});

const OWN = { bar: 20, dumbbell: 2, otherBar: 10, plates: [25, 20, 15, 10, 5, 2.5, 1.25] };

describe('loading a target', () => {
  it('names the loads on both sides of a weight no plates make', () => {
    const result = breakDown(81, loadingOf('barbell', OWN));
    expect(result).toMatchObject({ exact: false, loaded: 80, below: 80, above: 82.5, sides: 2 });
  });

  it('puts everything on one side of a machine without a bar', () => {
    const result = breakDown(40, loadingOf('none', OWN));
    expect(result).toMatchObject({ exact: true, bar: 0, sides: 1 });
    expect(result.perSide).toEqual([
      { plate: 25, count: 1 },
      { plate: 15, count: 1 },
    ]);
  });

  it('takes the plates of the gym where it has its own', () => {
    const gym = { weights: { plates: { bar: 15, plates: [10] } } } as Pick<Gym, 'weights'>;
    const own = { ...OWN, dumbbell: 1, otherBar: 9 };
    expect(platesAt(gym, own)).toEqual({ ...DEFAULT_PLATES, bar: 15, plates: [10] });
    expect(platesAt({ weights: null } as Pick<Gym, 'weights'>, OWN)).toBe(OWN);
    expect(platesAt(undefined, OWN)).toBe(OWN);
  });
});
