import { describe, expect, it } from 'vitest';
import { isOfMenu, menuKey } from './Menu';

describe('the keys of an open menu', () => {
  it('closes it, also while the focus is still on its button', () => {
    expect(menuKey('Escape', 0, 3)).toBe('close');
    expect(menuKey('Escape', -1, 3)).toBe('close');
    expect(menuKey('Escape', -1, 0)).toBe('close');
    expect(menuKey('Tab', 1, 3)).toBe('close');
  });

  it('walks its actions round and round', () => {
    expect([-1, 0, 2].map((at) => menuKey('ArrowDown', at, 3))).toEqual([0, 1, 0]);
    expect([-1, 0, 2].map((at) => menuKey('ArrowUp', at, 3))).toEqual([2, 2, 1]);
    expect([menuKey('Home', 2, 3), menuKey('End', 0, 3)]).toEqual([0, 2]);
  });

  it('leaves the other keys to the action in focus', () => {
    expect(menuKey('Enter', 0, 3)).toBeNull();
    expect(menuKey(' ', 0, 3)).toBeNull();
    expect(menuKey('ArrowDown', -1, 0)).toBeNull();
  });
});

describe('what is done in a menu', () => {
  const within = (...marks: string[]) =>
    ({
      closest: (selector: string) => marks.find((mark) => selector.includes(mark)) ?? null,
    }) as unknown as EventTarget;

  it('is told from what is done in the row that holds it', () => {
    expect(isOfMenu(within('[aria-haspopup="menu"]'))).toBe(true);
    expect(isOfMenu(within('[role="menu"]'))).toBe(true);
    expect(isOfMenu(within())).toBe(false);
  });
});
