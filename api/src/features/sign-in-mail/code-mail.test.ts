import { readFile } from 'node:fs/promises';
import { describe, expect, it } from 'vitest';
import { codeFor, codeMail, hookPayload } from './code-mail.js';

const payload = (action: string, data: object = {}, user: object = {}) =>
  hookPayload.parse({
    user: { email: 'anna@example.com', ...user },
    email_data: { token: '123456', email_action_type: action, ...data },
  });

describe('the mail with a sign-in code', () => {
  it.each(['signup', 'magiclink', 'email', 'recovery'])('goes to the lifter for %s', (action) => {
    expect(codeFor(payload(action))).toEqual({ to: 'anna@example.com', code: '123456' });
  });

  it('goes to the new address when the address changes', () => {
    const change = payload('email_change', { token_new: '654321' }, { new_email: 'b@example.com' });
    expect(codeFor(change)).toEqual({ to: 'b@example.com', code: '654321' });
    expect(codeFor(payload('email_change'))?.to).toBe('anna@example.com');
  });

  it('is not sent for what has no code', () => {
    expect(codeFor(payload('invite'))).toBeNull();
    expect(codeFor(payload('magiclink', { token: '' }))).toBeNull();
  });

  it('reads as the one Supabase sends on the local stack', async () => {
    const template = new URL('../../../../db/supabase/templates/otp.html', import.meta.url);
    const local = await readFile(template, 'utf8');
    expect(codeMail('123456').html).toBe(local.replace('{{ .Token }}', '123456'));
  });
});
