import type { FastifyInstance, FastifyReply, FastifyRequest } from 'fastify';
import { codeFor, codeMail, hookPayload } from './code-mail.js';
import type { MailSender } from './graph-mail.js';
import { rejectionOf } from './hook-signature.js';

export const SIGN_IN_MAIL_HOOK = '/v1/hooks/auth/send-email';

export interface SignInMailOptions {
  /** The secret Supabase signs its calls with. */
  hookSecret: string;
  send: MailSender;
  /** Addresses that are mailed nothing: the demo account of the stores' reviewers. */
  isSilentFor: (email: string) => boolean;
  now: () => Date;
}

/** Supabase reads this shape, not problem+json. */
const refuse = (reply: FastifyReply, status: number, message: string) =>
  reply.status(status).send({ error: { http_code: status, message } });

function header(request: FastifyRequest, name: string): string | undefined {
  const value = request.headers[name];
  return typeof value === 'string' ? value : undefined;
}

function payloadOf(body: string) {
  try {
    return hookPayload.safeParse(JSON.parse(body)).data;
  } catch {
    return undefined;
  }
}

async function answer(
  { hookSecret, send, isSilentFor, now }: SignInMailOptions,
  request: FastifyRequest,
  reply: FastifyReply,
) {
  const body = typeof request.body === 'string' ? request.body : '';
  const headers = {
    id: header(request, 'webhook-id'),
    timestamp: header(request, 'webhook-timestamp'),
    signature: header(request, 'webhook-signature'),
  };
  const reason = rejectionOf(hookSecret, headers, body, now());
  if (reason !== null) {
    request.log.warn({ reason }, 'sign-in mail: call turned away');
    return refuse(reply, 401, 'Invalid webhook signature');
  }
  const payload = payloadOf(body);
  if (payload === undefined) return refuse(reply, 400, 'Invalid hook payload');
  const mail = codeFor(payload);
  if (mail === null || isSilentFor(mail.to)) return reply.send({});
  try {
    await send(mail.to, codeMail(mail.code));
  } catch (error) {
    request.log.error({ err: error }, 'sign-in mail: not delivered');
    return refuse(reply, 502, 'The e-mail could not be sent');
  }
  return reply.send({});
}

/**
 * The "Send Email" hook of Supabase Auth: Supabase posts the one-time code here and this server
 * mails it, because the mailbox is one Supabase cannot sign in to (Microsoft 365 has no password
 * for SMTP). Only a call signed with the hook's secret is heard; it is not part of the public API.
 */
export function registerSignInMailRoutes(app: FastifyInstance, options: SignInMailOptions): void {
  // In a scope of its own: only here the body stays the text that was signed.
  void app.register((scope, _options, done) => {
    scope.addContentTypeParser('application/json', { parseAs: 'string' }, (_request, body, next) =>
      next(null, body),
    );
    scope.post(SIGN_IN_MAIL_HOOK, { schema: { hide: true } }, (request, reply) =>
      answer(options, request, reply),
    );
    done();
  });
}
