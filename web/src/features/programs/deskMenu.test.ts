import { describe, expect, it, vi } from 'vitest';
import { deskMenu } from './deskMenu';

const view = (over = {}) => ({ has: true, isOpen: false, show: vi.fn(), ...over });
const menu = (isWide: boolean, shown = view()) =>
  deskMenu({ view: shown, isWide, reset: null, onDialog: vi.fn(), onExport: vi.fn() });
const labels = (...args: Parameters<typeof menu>) => menu(...args).map(({ label }) => label);

describe("the menu of the program's bar", () => {
  it('leaves out what the bar shows itself', () => {
    expect(labels(true)).toEqual(['Program settings…', 'Techniques…', 'Export']);
  });

  it('takes the check and the schedule where the bar has no room', () => {
    expect(labels(false).slice(0, 3)).toEqual(['Plan check', 'Schedule…', 'Program settings…']);
    const shown = view();
    menu(false, shown)[0]?.onSelect();
    expect(shown.show).toHaveBeenCalledWith(true);
  });

  it('has no check to open while it is open, or for a coach', () => {
    expect(labels(false, view({ isOpen: true }))[0]).toBe('Schedule…');
    expect(labels(false, view({ has: false }))[0]).toBe('Schedule…');
  });
});
