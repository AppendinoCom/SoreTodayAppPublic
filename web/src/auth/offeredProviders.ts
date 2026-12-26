import type { Instance } from '../api/types';
import type { OAuthProviderName } from './supabase';

const OAUTH: readonly OAuthProviderName[] = ['google', 'apple'];

/**
 * The outside accounts this server signs in with, from its instance document (ADR 0003). None
 * until the server answered: a button that cannot work is not shown.
 */
export function offeredProviders(
  instance: Pick<Instance, 'auth'> | undefined,
): OAuthProviderName[] {
  const offered: readonly string[] = instance?.auth.providers ?? [];
  return OAUTH.filter((provider) => offered.includes(provider));
}
