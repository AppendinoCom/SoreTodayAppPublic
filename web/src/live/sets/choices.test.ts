import { describe, expect, it } from 'vitest';
import { choiceNamed } from './choices';

const yellow = { label: 'Light', color: '#F9D648', aka: ['Yellow', 'Gelb'] };
const red = { label: 'Red', color: '#D94141', aka: [] };

describe('a load picked from a list', () => {
  it('is found by its name and by the names it had before', () => {
    expect(choiceNamed([yellow, red], 'gelb')).toBe(yellow);
    expect(choiceNamed([yellow, red], ' Red ')).toBe(red);
    expect(choiceNamed([yellow, red], 'Blue')).toBeUndefined();
  });
});
