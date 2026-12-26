import { describe, expect, it } from 'vitest';
import { scopeText, scopeWeeks } from './reach';

describe('the weeks a change of the narrow editor goes to', () => {
  it('are the picked one, or it and the later ones', () => {
    expect(scopeWeeks(3, false, 5)).toBe(3);
    expect(scopeWeeks(3, true, 5)).toEqual([3, 4, 5]);
    expect(scopeText(3, [3, 4, 5], 'Week')).toBe('from week 3 on');
    expect(scopeText(3, 3, 'Cycle')).toBe('cycle 3');
  });

  it('stay what they are where nothing else is offered', () => {
    // The first week and all later ones is every week, which has a choice of its own.
    expect(scopeWeeks(1, true, 5)).toBe(1);
    expect(scopeWeeks(5, true, 5)).toBe(5);
    expect(scopeWeeks('all', true, 5)).toBe('all');
    expect(scopeText('all', 'all', 'Week')).toBe('all weeks');
  });
});
