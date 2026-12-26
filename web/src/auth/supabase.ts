import { createClient, isAuthError, type SupabaseClient } from '@supabase/supabase-js';
import { config } from '../config';
import { t } from '../text/text';

/**
 * Supabase Auth only (sessions and identity); all training data goes through the Sore Today API.
 * Null when the build has no Supabase configuration (docs/SYNC_CLIENT.md: no config, no account).
 */
export const supabase: SupabaseClient | null = config.configured
  ? createClient(config.supabaseUrl, config.supabaseKey, {
      auth: {
        persistSession: true,
        autoRefreshToken: true,
        detectSessionInUrl: true,
        flowType: 'pkce',
      },
    })
  : null;

export type OAuthProviderName = 'google' | 'apple';

export function explainAuthError(error: unknown, context: 'code' | 'send' | 'oauth'): string {
  const message = error instanceof Error ? error.message : String(error);
  const lower = message.toLowerCase();
  if (lower.includes('provider is not enabled') || lower.includes('unsupported provider')) {
    return t(
      'This sign-in provider is not enabled for this project yet. Use the e-mail code instead.',
    );
  }
  if (context === 'code' && (lower.includes('invalid') || lower.includes('expired'))) {
    return t('That code is not valid or has expired. Send a new one and try again.');
  }
  if (lower.includes('fetch') || lower.includes('network') || lower.includes('failed to fetch')) {
    return t('The sign-in service could not be reached. Check your connection and try again.');
  }
  if (isAuthError(error) && error.status === 429) {
    return t('Too many attempts. Wait a moment and try again.');
  }
  return context === 'send'
    ? t('The e-mail code could not be sent. Check the address and try again.')
    : t('Sign-in did not work. Try again.');
}
