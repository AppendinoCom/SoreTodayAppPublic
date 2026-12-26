import { describe, expect, it } from 'vitest';
import type { Instance } from '../api/types';
import { offeredProviders } from './offeredProviders';

const instance = (providers: Instance['auth']['providers']) =>
  ({ auth: { providers } }) as Pick<Instance, 'auth'>;

describe('the ways to sign in the login offers', () => {
  it('shows only what the server has on', () => {
    expect(offeredProviders(instance(['email']))).toEqual([]);
    expect(offeredProviders(instance(['email', 'apple']))).toEqual(['apple']);
    expect(offeredProviders(instance(['apple', 'google', 'email']))).toEqual(['google', 'apple']);
  });

  it('shows none while the server has not answered', () => {
    expect(offeredProviders(undefined)).toEqual([]);
  });
});
