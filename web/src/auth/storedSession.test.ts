import { AuthApiError, AuthRetryableFetchError } from '@supabase/supabase-js';
import { describe, expect, it } from 'vitest';
import { memoryStorage } from '../live/testWorkout';
import { isPassingAuthError, sessionKey, storedSession } from './storedSession';

const URL = 'https://abcd.supabase.co';

describe('the sign-in without a signal', () => {
  it('is found where the sign-in library keeps it, run out or not', () => {
    expect(sessionKey(URL)).toBe('sb-abcd-auth-token');
    const storage = memoryStorage();
    expect(storedSession(storage, URL)).toBeNull();
    const session = { user: { id: 'u1' }, refresh_token: 'r', expires_at: 1 };
    storage.setItem(sessionKey(URL), JSON.stringify(session));
    expect(storedSession(storage, URL)).toEqual(session);
    storage.setItem(sessionKey(URL), '{"access_token":"a"}');
    expect(storedSession(storage, URL)).toBeNull();
  });

  it('lasts through a lost connection, not through a refusal', () => {
    expect(isPassingAuthError(new AuthRetryableFetchError('fetch failed', 0))).toBe(true);
    expect(isPassingAuthError(new AuthApiError('revoked', 400, 'refresh_token_not_found'))).toBe(
      false,
    );
    expect(isPassingAuthError(null)).toBe(false);
  });
});
