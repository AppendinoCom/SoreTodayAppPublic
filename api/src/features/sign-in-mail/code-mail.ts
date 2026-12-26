import { z } from 'zod';
import type { OutgoingMail } from './graph-mail.js';

/** What Supabase tells its "Send Email" hook, as far as a sign-in code needs it. */
export const hookPayload = z.object({
  user: z.object({ email: z.string().min(1), new_email: z.string().optional() }),
  email_data: z.object({
    token: z.string().default(''),
    token_new: z.string().default(''),
    email_action_type: z.string(),
  }),
});

const SIGN_IN_ACTIONS: ReadonlySet<string> = new Set(['signup', 'magiclink', 'email', 'recovery']);

/** Who gets which code; null for a mail without one (an invite, a notice), which is not sent. */
export function codeFor(
  payload: z.output<typeof hookPayload>,
): { to: string; code: string } | null {
  const { user, email_data: data } = payload;
  if (SIGN_IN_ACTIONS.has(data.email_action_type)) {
    return data.token === '' ? null : { to: user.email, code: data.token };
  }
  if (data.email_action_type !== 'email_change') return null;
  if (user.new_email && data.token_new) return { to: user.new_email, code: data.token_new };
  return data.token === '' ? null : { to: user.email, code: data.token };
}

const ESCAPED: Readonly<Record<string, string>> = { '&': '&amp;', '<': '&lt;', '>': '&gt;' };

/** The mail with a sign-in code: the words of db/supabase/templates/otp.html (a test compares). */
export function codeMail(code: string): OutgoingMail {
  const shown = code.replace(/[&<>]/g, (char) => ESCAPED[char] ?? char);
  return {
    subject: 'Your Sore Today code',
    html: `<h2>Your Sore Today code</h2>
<p>Enter this code to sign in:</p>
<p style="font-size: 28px; font-weight: 700; letter-spacing: 4px">${shown}</p>
<p>It works for one hour. If you did not ask for it, ignore this e-mail.</p>
`,
  };
}
