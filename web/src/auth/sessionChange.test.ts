import { describe, expect, it } from 'vitest';
import { shouldDropAccountData } from './sessionChange';

const first = { previousUser: undefined, storedClientOwner: null, hasStoredClient: false };

describe('dropping account data when the session changes', () => {
  it('keeps the cache on a first load signed out, so public pages finish loading', () => {
    expect(shouldDropAccountData({ ...first, user: null })).toBe(false);
  });

  it('drops it when signing out, when another account signs in, or for a stale client', () => {
    expect(shouldDropAccountData({ ...first, previousUser: 'a', user: null })).toBe(true);
    expect(shouldDropAccountData({ ...first, previousUser: 'a', user: 'b' })).toBe(true);
    expect(shouldDropAccountData({ ...first, user: null, hasStoredClient: true })).toBe(true);
    expect(shouldDropAccountData({ ...first, user: 'a', storedClientOwner: 'b' })).toBe(true);
  });

  it('keeps it while the same account stays signed in', () => {
    expect(
      shouldDropAccountData({
        ...first,
        previousUser: 'a',
        user: 'a',
        storedClientOwner: 'a',
        hasStoredClient: true,
      }),
    ).toBe(false);
  });
});
