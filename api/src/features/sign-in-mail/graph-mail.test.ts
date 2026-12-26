import { describe, expect, it } from 'vitest';
import { createGraphMailSender, MailDeliveryError, type GraphMailConfig } from './graph-mail.js';

const config: GraphMailConfig = {
  tenantId: 'tenant-1',
  clientId: 'client-1',
  clientSecret: 'secret-1',
  senderMailbox: 'contact@example.test',
  fromAddress: 'no-reply@example.test',
};
const mail = { subject: 'Your code', html: '<p>123456</p>' };
const TO = 'anna@example.com';

const isLogin = (url: string) => url.startsWith('https://login.microsoftonline.com/');

function microsoft(sent: () => Response = () => new Response(null, { status: 202 })) {
  let clock = Date.parse('2026-12-24T10:00:00Z');
  const calls: { url: string; init: RequestInit }[] = [];
  const fetchImpl: typeof fetch = async (input, init = {}) => {
    const url = String(input);
    calls.push({ url, init });
    const token = `token-${calls.filter((call) => isLogin(call.url)).length}`;
    return isLogin(url) ? Response.json({ access_token: token, expires_in: 3600 }) : sent();
  };
  const send = createGraphMailSender(config, { fetchImpl, now: () => new Date(clock) });
  const tokensAsked = () => calls.filter((call) => isLogin(call.url)).length;
  return { send, calls, tokensAsked, pass: (seconds: number) => (clock += seconds * 1000) };
}

describe('mail through Microsoft Graph', () => {
  it('signs in as the app and sends from the mailbox under the address people see', async () => {
    const { send, calls } = microsoft();
    await send(TO, mail);
    const [login, sent] = calls;
    expect(login?.url).toBe('https://login.microsoftonline.com/tenant-1/oauth2/v2.0/token');
    expect(Object.fromEntries(login?.init.body as URLSearchParams)).toEqual({
      grant_type: 'client_credentials',
      client_id: 'client-1',
      client_secret: 'secret-1',
      scope: 'https://graph.microsoft.com/.default',
    });
    expect(sent?.url).toBe(
      'https://graph.microsoft.com/v1.0/users/contact%40example.test/sendMail',
    );
    expect(sent?.init.headers).toMatchObject({ Authorization: 'Bearer token-1' });
    expect(JSON.parse(String(sent?.init.body))).toEqual({
      message: {
        subject: 'Your code',
        body: { contentType: 'HTML', content: '<p>123456</p>' },
        from: { emailAddress: { address: 'no-reply@example.test' } },
        toRecipients: [{ emailAddress: { address: TO } }],
      },
      saveToSentItems: false,
    });
  });

  it('keeps its token until five minutes before it expires', async () => {
    const { send, tokensAsked, pass } = microsoft();
    await send(TO, mail);
    pass(3600 - 301);
    await send(TO, mail);
    expect(tokensAsked()).toBe(1);
    pass(2);
    await send(TO, mail);
    expect(tokensAsked()).toBe(2);
  });

  it('asks for a new token after one that was not accepted', async () => {
    const { send, tokensAsked } = microsoft(() => new Response(null, { status: 401 }));
    await expect(send(TO, mail)).rejects.toThrow(MailDeliveryError);
    await expect(send(TO, mail)).rejects.toThrow(MailDeliveryError);
    expect(tokensAsked()).toBe(2);
  });

  it('says why Microsoft refused, without the mail or a long answer', async () => {
    const error = { code: 'ErrorAccessDenied', message: `Denied. ${'x'.repeat(500)}` };
    const { send } = microsoft(() => Response.json({ error }, { status: 403 }));
    const failure = (await send(TO, mail).catch((reason: unknown) => reason)) as Error;
    expect(failure.message).toMatch(
      /^Graph did not take the mail: 403 \(ErrorAccessDenied: Denied/,
    );
    expect(failure.message.length).toBeLessThan(400);
    expect(failure.message).not.toContain('123456');
  });

  it('keeps an answer it does not know to itself', async () => {
    const { send } = microsoft(() => new Response('<html>123456</html>', { status: 500 }));
    await expect(send(TO, mail)).rejects.toThrow(/^Graph did not take the mail: 500$/);
  });

  it('says when Entra gives no token', async () => {
    const body = { error: 'invalid_client', error_description: 'wrong secret' };
    const fetchImpl: typeof fetch = async () => Response.json(body, { status: 401 });
    await expect(createGraphMailSender(config, { fetchImpl })(TO, mail)).rejects.toThrow(
      'Entra gave no token: 401 (invalid_client: wrong secret)',
    );
  });
});
