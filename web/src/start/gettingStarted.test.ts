import { describe, expect, it } from 'vitest';
import type { GettingStarted } from '../api/types';
import { setupStanding } from './gettingStarted';

const data = (setup_needed: boolean): GettingStarted => ({
  setup_needed,
  setup_step: null,
  list_shown: false,
  steps: [],
});
const settled = { isError: false, isFetching: false };

describe('whether the first start is ahead', () => {
  it('is over where the settings say so, without asking the server', () => {
    expect(setupStanding(true, { ...settled, data: data(true) })).toBe('over');
  });

  it('follows the server once it answered', () => {
    expect(setupStanding(false, { ...settled, isFetching: true })).toBe('unknown');
    expect(setupStanding(false, { ...settled, data: data(true) })).toBe('ahead');
    expect(setupStanding(false, { ...settled, data: data(false) })).toBe('over');
  });

  it('waits for the new answer before it sends anyone to the first start', () => {
    const asking = { ...settled, isFetching: true };
    expect(setupStanding(false, { ...asking, data: data(true) })).toBe('unknown');
    expect(setupStanding(false, { ...asking, data: data(false) })).toBe('over');
  });

  it('keeps the portal open when the server cannot be asked', () => {
    expect(setupStanding(false, { isError: true, isFetching: false })).toBe('over');
  });
});
