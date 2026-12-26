import { describe, expect, it } from 'vitest';
import { fixed, signed } from './words';

describe('a number with fixed decimals', () => {
  it('has no sign when it rounds to nothing', () => {
    expect([-0.04, -0, 0, 0.04].map((value) => fixed(value))).toEqual(['0.0', '0.0', '0.0', '0.0']);
    expect(fixed(-0.4, 0)).toBe('0');
    expect(fixed(-0.004, 2)).toBe('0.00');
  });

  it('keeps the sign of any other below zero', () => {
    expect(fixed(-0.06)).toBe('-0.1');
    expect(signed(-0.06)).toBe('−0.1');
    expect(fixed(34)).toBe('34.0');
  });
});
