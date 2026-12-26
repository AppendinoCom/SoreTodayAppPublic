import { z } from 'zod';

/** Makes a one-time sign-in code for an address without mailing it. */
export type OneTimeCodes = (email: string) => Promise<string>;

/** Supabase gave no code. The message never holds what it answered: that may be a code. */
export class OneTimeCodeError extends Error {
  override name = 'OneTimeCodeError';
}

const TIMEOUT_MS = 10_000;
const answer = z.object({ email_otp: z.string().min(1) });

/**
 * `generate_link` of Supabase's admin API: for `magiclink` it makes the code a sign-in e-mail would
 * carry, answers with it as `email_otp` and mails nothing. An address without an account gets one.
 * https://supabase.com/docs/reference/javascript/auth-admin-generatelink
 */
export function createOneTimeCodes(
  supabaseUrl: string,
  serviceRoleKey: string,
  fetchImpl: typeof fetch = fetch,
): OneTimeCodes {
  return async (email) => {
    let response: Response;
    try {
      response = await fetchImpl(`${supabaseUrl}/auth/v1/admin/generate_link`, {
        method: 'POST',
        headers: {
          apikey: serviceRoleKey,
          authorization: `Bearer ${serviceRoleKey}`,
          'content-type': 'application/json',
        },
        body: JSON.stringify({ type: 'magiclink', email }),
        signal: AbortSignal.timeout(TIMEOUT_MS),
      });
    } catch (error) {
      const kind = error instanceof Error ? error.name : 'unknown error';
      throw new OneTimeCodeError(`Supabase could not be reached: ${kind}`);
    }
    if (!response.ok) throw new OneTimeCodeError(`Supabase answered ${response.status}`);
    const body = answer.safeParse(await response.json().catch(() => null));
    if (!body.success) throw new OneTimeCodeError('Supabase answered without a code');
    return body.data.email_otp;
  };
}
