import { describe, expect, it } from 'vitest';
import { takesPlates } from './plateLoading';

describe('the plates button of an exercise', () => {
  const at = (...items: string[]) => ({ items });

  it('is there for what plates go on, whatever the gym', () => {
    expect(takesPlates('barbell', at('dumbbell'))).toBe(true);
    expect(takesPlates('none', null)).toBe(true);
    expect(takesPlates(null, at('dumbbell-handles'))).toBe(false);
  });

  it('is there for dumbbells only where they are loaded', () => {
    expect(takesPlates('dumbbell', at('dumbbell', 'dumbbell-handles'))).toBe(false);
    expect(takesPlates('dumbbell', at('adjustable-dumbbells'))).toBe(false);
    expect(takesPlates('dumbbell', at('dumbbell-handles', 'weight-plates'))).toBe(true);
    expect(takesPlates('dumbbell', at('barbell', 'weight-plates'))).toBe(false);
    expect(takesPlates('dumbbell', null)).toBe(false);
    expect(takesPlates('dumbbell', undefined)).toBe(false);
  });
});
