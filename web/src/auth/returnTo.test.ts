import { beforeEach, describe, expect, it, vi } from 'vitest';
import { forgetReturnTo, rememberReturnTo, returnAsSomeoneElse, takeReturnTo } from './returnTo';

describe('returnTo', () => {
  beforeEach(() => {
    const kept = new Map<string, string>();
    vi.stubGlobal('window', {
      sessionStorage: {
        getItem: (key: string) => kept.get(key) ?? null,
        setItem: (key: string, value: string) => kept.set(key, value),
        removeItem: (key: string) => kept.delete(key),
      },
    });
    takeReturnTo();
  });

  it('brings a signed-out visitor back to the page they opened', () => {
    rememberReturnTo('/coaching/join/abc');
    expect(takeReturnTo()).toBe('/coaching/join/abc');
    expect(takeReturnTo()).toBe('/');
  });

  it('does not send the next account to the page the last one signed out from', () => {
    forgetReturnTo('/coaching/clients/sam');
    rememberReturnTo('/coaching/clients/sam');
    expect(takeReturnTo()).toBe('/');
  });

  it('still keeps an invite link opened after signing out', () => {
    forgetReturnTo('/coaching/clients/sam');
    rememberReturnTo('/coaching/join/abc');
    expect(takeReturnTo()).toBe('/coaching/join/abc');
  });

  it('brings another account back to the app that asked to be let in', () => {
    forgetReturnTo('/authorize?client_id=a');
    returnAsSomeoneElse('/authorize?client_id=a');
    rememberReturnTo('/authorize?client_id=a');
    expect(takeReturnTo()).toBe('/authorize?client_id=a');
  });
});
