import { afterAll, beforeAll, beforeEach, describe, expect, it, vi } from 'vitest';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import { MailDeliveryError, type MailSender } from './graph-mail.js';
import { signHookBody } from './hook-signature.js';
import { SIGN_IN_MAIL_HOOK } from './sign-in-mail.routes.js';

const NOW = new Date('2026-12-24T10:00:00Z');
const SECRET = `v1,whsec_${Buffer.from('hook-secret').toString('base64')}`;
const graph = {
  ...{ tenantId: 't', clientId: 'c', clientSecret: 's' },
  ...{ senderMailbox: 'contact@example.test', fromAddress: 'no-reply@example.test' },
};
const code = (action = 'magiclink', email = 'anna@example.com') =>
  JSON.stringify({
    user: { email },
    email_data: { token: '123456', email_action_type: action },
  });

const send = vi.fn<MailSender>();
const lines: string[] = [];
let api: TestApi;

beforeAll(async () => {
  api = await startTestApi({
    config: {
      signInMail: { hookSecret: SECRET, graph },
      review: { email: 'review@example.test', code: null },
      logLevel: 'info',
    },
    now: () => NOW,
    dependencies: { sendMail: send, logStream: { write: (line) => void lines.push(line) } },
  });
});
beforeEach(() => {
  send.mockReset().mockResolvedValue(undefined);
  lines.length = 0;
});
afterAll(() => api.close());

function call(payload: string, secret = SECRET) {
  const at = NOW.getTime() / 1000;
  const headers = {
    'content-type': 'application/json',
    'webhook-id': 'msg_1',
    'webhook-timestamp': String(at),
    'webhook-signature': signHookBody(secret, 'msg_1', at, payload),
  };
  return api.app.inject({ method: 'POST', url: SIGN_IN_MAIL_HOOK, headers, payload });
}

describe('the Send Email hook of Supabase', () => {
  it('mails the code and says so', async () => {
    const response = await call(code());
    expect([response.statusCode, response.json()]).toEqual([200, {}]);
    expect(send).toHaveBeenCalledExactlyOnceWith(
      'anna@example.com',
      expect.objectContaining({ html: expect.stringContaining('123456') as string }),
    );
  });

  it('mails nothing to the reviewers’ demo account', async () => {
    const response = await call(code('magiclink', 'Review@example.test'));
    expect([response.statusCode, response.json()]).toEqual([200, {}]);
    expect(send).not.toHaveBeenCalled();
  });

  it('hears nobody but Supabase', async () => {
    const other = `v1,whsec_${Buffer.from('other').toString('base64')}`;
    const response = await call(code(), other);
    expect(response.statusCode).toBe(401);
    expect(response.json()).toEqual({
      error: { http_code: 401, message: 'Invalid webhook signature' },
    });
    const plain = await api.anonymous('POST', SIGN_IN_MAIL_HOOK);
    expect(plain.statusCode).toBe(401);
    expect(send).not.toHaveBeenCalled();
  });

  it('sends nothing for a mail without a code and refuses what it cannot read', async () => {
    expect((await call(code('invite'))).statusCode).toBe(200);
    expect((await call('{"user":1}')).statusCode).toBe(400);
    expect((await call('not json')).statusCode).toBe(400);
    expect(send).not.toHaveBeenCalled();
  });

  it('tells Supabase when the mail did not go, and logs neither the address nor the code', async () => {
    send.mockRejectedValue(new MailDeliveryError('Graph did not take the mail: 403'));
    const response = await call(code());
    expect(response.statusCode).toBe(502);
    expect(lines.join('')).toContain('403');
    expect(lines.join('')).not.toMatch(/anna@example\.com|123456/);
  });

  it('is not there on a server that mails no codes', async () => {
    const without = await startTestApi();
    try {
      const response = await without.anonymous('POST', SIGN_IN_MAIL_HOOK);
      expect(response.statusCode).toBe(404);
    } finally {
      await without.close();
    }
  });
});
