import { describe, expect, it } from 'vitest';

import shared from '../../../../fixtures/plate-loading.json' with { type: 'json' };
import { PlateLoading } from './plate-loading.js';

/** The cases the app and the web read too (`fixtures/plate-loading.json`). */
describe('the loadable weights around one', () => {
  it.each(shared.loads.map((each) => [each.name, each] as const))('%s', (_name, each) => {
    const { bar, plates, sides, weight, atOrBelow, atOrAbove } = each;
    const loading = new PlateLoading({ bar, plates, sides });
    expect(loading.atOrBelow(weight)).toBe(atOrBelow);
    expect(loading.atOrAbove(weight)).toBe(atOrAbove);
  });
});
