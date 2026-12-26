import { AuthApiError } from '@supabase/supabase-js';
import { describe, expect, it } from 'vitest';
import { explainAuthError } from './supabase';

const refused = (message: string, status: number, code: string) =>
  new AuthApiError(message, status, code);

describe('what the login says when a code does not go out', () => {
  it('asks to wait when codes were asked for too fast, and does not blame the address', () => {
    const soon = refused(
      'For security purposes, you can only request this after 12 seconds.',
      429,
      'over_email_send_rate_limit',
    );
    expect(explainAuthError(soon, 'send')).toBe('Too many attempts. Wait a moment and try again.');
  });

  it('asks to check the address when the server does not take it', () => {
    const address = refused('Unable to validate email address', 400, 'validation_failed');
    expect(explainAuthError(address, 'send')).toContain('Check the address');
  });
});
