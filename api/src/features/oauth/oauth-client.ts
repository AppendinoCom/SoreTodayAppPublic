import { z } from 'zod';

/**
 * The apps that connect (RFC 7591). Anyone may register one, so nothing is stored for it: the
 * `client_id` this server hands out is the registration itself, the name and the redirect URIs in
 * base64url. It proves nothing about who the app is; the consent page therefore shows where the
 * answer goes, and only the lifter's "Allow" gives access.
 */
export interface OAuthClient {
  name: string;
  redirectUris: string[];
}

const PREFIX = 'app_';
const MAX_REDIRECT_URIS = 10;

/** Schemes that run or read something in the browser instead of opening an app. */
const UNSAFE_SCHEMES = new Set([
  ...['javascript:', 'data:', 'vbscript:', 'blob:', 'file:', 'about:', 'view-source:'],
  ...['http:', 'ftp:', 'ws:', 'wss:'],
]);
const LOOPBACK_HOSTS = new Set(['localhost', '127.0.0.1', '[::1]']);

function parse(uri: string): URL | null {
  try {
    return new URL(uri);
  } catch {
    return null;
  }
}

const isLoopback = (url: URL): boolean =>
  url.protocol === 'http:' && LOOPBACK_HOSTS.has(url.hostname);

/** `https`, `http` on this very device (RFC 8252 §7.3), or an app's own scheme (`cursor://…`). */
export function isAllowedRedirect(uri: string): boolean {
  const url = parse(uri);
  if (url === null || url.hash !== '' || url.username !== '' || url.password !== '') return false;
  if (url.protocol === 'https:') return url.hostname !== '';
  return isLoopback(url) || !UNSAFE_SCHEMES.has(url.protocol);
}

/** Whether a registered URI covers the asked one: the same, on loopback with any port. */
function covers(registered: string, asked: string): boolean {
  if (registered === asked) return true;
  const [a, b] = [parse(registered), parse(asked)];
  if (a === null || b === null || !isLoopback(a) || !isLoopback(b)) return false;
  return a.hostname === b.hostname && a.pathname === b.pathname && a.search === b.search;
}

export function mayRedirectTo(client: OAuthClient, uri: string): boolean {
  return isAllowedRedirect(uri) && client.redirectUris.some((known) => covers(known, uri));
}

/** Where the lifter is sent after the consent, as the page says it. */
export function redirectTarget(uri: string): { host: string; device: boolean } {
  const url = new URL(uri);
  if (isLoopback(url)) return { host: url.hostname, device: true };
  if (url.protocol === 'https:') return { host: url.hostname, device: false };
  return { host: `${url.protocol}//${url.host}`, device: true };
}

/** One line of plain text: a name is shown on the consent page as the app wrote it. */
function plainName(name: string): string {
  const line = name
    .replace(/[\p{C}\p{Zl}\p{Zp}]/gu, ' ')
    .replace(/\s+/g, ' ')
    .trim();
  return [...line].slice(0, 60).join('') || 'An app';
}

export const clientRegistration = z.object({
  client_name: z.string().max(500).optional(),
  redirect_uris: z
    .array(z.string().min(1).max(500).refine(isAllowedRedirect))
    .min(1)
    .max(MAX_REDIRECT_URIS),
});

const encodedClient = z.object({
  n: z.string(),
  r: z.array(z.string()).min(1).max(MAX_REDIRECT_URIS),
});

export function registerClient(input: z.output<typeof clientRegistration>): {
  clientId: string;
  client: OAuthClient;
} {
  const client = {
    name: plainName(input.client_name ?? ''),
    redirectUris: [...new Set(input.redirect_uris)],
  };
  const json = JSON.stringify({ n: client.name, r: client.redirectUris });
  return { clientId: PREFIX + Buffer.from(json, 'utf8').toString('base64url'), client };
}

/** The registration a `client_id` holds, checked again as if it were new; null when it is none. */
export function clientOf(clientId: string): OAuthClient | null {
  if (!clientId.startsWith(PREFIX) || clientId.length > 8000) return null;
  let decoded: unknown;
  try {
    decoded = JSON.parse(Buffer.from(clientId.slice(PREFIX.length), 'base64url').toString('utf8'));
  } catch {
    return null;
  }
  const raw = encodedClient.safeParse(decoded);
  if (!raw.success) return null;
  const input = clientRegistration.safeParse({
    client_name: raw.data.n.slice(0, 500),
    redirect_uris: raw.data.r,
  });
  return input.success ? registerClient(input.data).client : null;
}
