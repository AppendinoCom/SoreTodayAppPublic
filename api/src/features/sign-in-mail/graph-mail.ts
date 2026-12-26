import { z } from 'zod';

/** Refresh this long before the access token really expires. */
const REFRESH_MARGIN_MS = 5 * 60 * 1000;
/** Supabase waits five seconds for its hook, so a mail that takes longer has failed anyway. */
const SEND_TIMEOUT_MS = 4_500;
const MAX_DETAIL_LENGTH = 300;
const GRAPH_URL = 'https://graph.microsoft.com/v1.0';
const LOGIN_URL = 'https://login.microsoftonline.com';

/** An app registration in Microsoft Entra with the application permission `Mail.Send`. */
export interface GraphMailConfig {
  tenantId: string;
  clientId: string;
  clientSecret: string;
  /** The mailbox that sends. */
  senderMailbox: string;
  /** The address the lifter sees; the mailbox itself or one of its aliases. */
  fromAddress: string;
}

export interface OutgoingMail {
  subject: string;
  html: string;
}

export type MailSender = (to: string, mail: OutgoingMail) => Promise<void>;

/** Microsoft did not take the mail. The message has its error code, never the mail or the address. */
export class MailDeliveryError extends Error {
  constructor(message: string) {
    super(message);
    this.name = 'MailDeliveryError';
  }
}

const errorSchema = z.object({
  error: z.union([
    z.object({ code: z.string().optional(), message: z.string().optional() }),
    z.string(),
  ]),
  error_description: z.string().optional(),
});

/** ` (code: message)` of a failed answer; empty for a body in another shape, which is not echoed. */
async function detailOf(response: Response): Promise<string> {
  const body = errorSchema.safeParse(await response.json().catch(() => null));
  if (!body.success) return '';
  const { error, error_description: description } = body.data;
  const [code, message] =
    typeof error === 'string' ? [error, description] : [error.code, error.message];
  const parts = [code, message?.slice(0, MAX_DETAIL_LENGTH)].filter(Boolean);
  return parts.length > 0 ? ` (${parts.join(': ')})` : '';
}

const tokenSchema = z.object({ access_token: z.string(), expires_in: z.number() });

interface GraphMailDeps {
  fetchImpl?: typeof fetch;
  now?: () => Date;
}

/** The app's own token (client credentials), kept in memory until shortly before it expires. */
function createTokenSource(config: GraphMailConfig, fetchImpl: typeof fetch, now: () => Date) {
  let kept: { token: string; refreshAt: number } | null = null;
  return {
    forget() {
      kept = null;
    },
    async token(signal: AbortSignal): Promise<string> {
      if (kept && now().getTime() < kept.refreshAt) return kept.token;
      const url = `${LOGIN_URL}/${encodeURIComponent(config.tenantId)}/oauth2/v2.0/token`;
      const body = new URLSearchParams({
        grant_type: 'client_credentials',
        client_id: config.clientId,
        client_secret: config.clientSecret,
        scope: 'https://graph.microsoft.com/.default',
      });
      const response = await fetchImpl(url, { method: 'POST', body, signal });
      if (!response.ok) {
        const detail = await detailOf(response);
        throw new MailDeliveryError(`Entra gave no token: ${response.status}${detail}`);
      }
      const { access_token: token, expires_in: seconds } = tokenSchema.parse(await response.json());
      kept = { token, refreshAt: now().getTime() + seconds * 1000 - REFRESH_MARGIN_MS };
      return token;
    },
  };
}

/** Sends mail from a Microsoft 365 mailbox through Microsoft Graph. */
export function createGraphMailSender(
  config: GraphMailConfig,
  { fetchImpl = fetch, now = () => new Date() }: GraphMailDeps = {},
): MailSender {
  const tokens = createTokenSource(config, fetchImpl, now);
  const url = `${GRAPH_URL}/users/${encodeURIComponent(config.senderMailbox)}/sendMail`;
  return async (to, mail) => {
    const signal = AbortSignal.timeout(SEND_TIMEOUT_MS);
    const token = await tokens.token(signal);
    const message = {
      subject: mail.subject,
      body: { contentType: 'HTML', content: mail.html },
      from: { emailAddress: { address: config.fromAddress } },
      toRecipients: [{ emailAddress: { address: to } }],
    };
    const response = await fetchImpl(url, {
      method: 'POST',
      headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({ message, saveToSentItems: false }),
      signal,
    });
    if (response.status === 202) return;
    if (response.status === 401) tokens.forget();
    const detail = await detailOf(response);
    throw new MailDeliveryError(`Graph did not take the mail: ${response.status}${detail}`);
  };
}
