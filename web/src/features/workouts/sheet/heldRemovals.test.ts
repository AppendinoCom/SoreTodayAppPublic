import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { HeldRemovals, UNDO_MS } from './heldRemovals';

describe('removed exercises', () => {
  beforeEach(() => void vi.useFakeTimers());
  afterEach(() => void vi.useRealTimers());

  it('are sent once their Undo is over, each once', () => {
    const send = vi.fn();
    const held = new HeldRemovals(send);
    held.hold('a');
    vi.advanceTimersByTime(UNDO_MS - 1);
    expect(send).not.toHaveBeenCalled();
    vi.advanceTimersByTime(1);
    held.flush();
    expect(send.mock.calls).toEqual([['a']]);
  });

  it('taken back in time are never sent', () => {
    const send = vi.fn();
    const held = new HeldRemovals(send);
    held.hold('a');
    expect(held.takeBack('a')).toBe(true);
    vi.advanceTimersByTime(UNDO_MS * 2);
    expect(send).not.toHaveBeenCalled();
    expect(held.takeBack('a')).toBe(false);
  });

  it('go at once when the page is left', () => {
    const send = vi.fn();
    const held = new HeldRemovals(send);
    held.hold('a');
    held.hold('b');
    held.flush();
    expect(send.mock.calls).toEqual([['a'], ['b']]);
  });
});
