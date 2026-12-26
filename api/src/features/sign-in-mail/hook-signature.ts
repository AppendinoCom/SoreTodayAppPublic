import { createHmac, timingSafeEqual } from 'node:crypto';

/** Standard Webhooks: a call signed longer ago (or further ahead) than this is a replay. */
const TOLERANCE_SECONDS = 5 * 60;
const BASE64 = /^[A-Za-z0-9+/]+={0,2}$/;

export interface HookHeaders {
  id: string | undefined;
  timestamp: string | undefined;
  signature: string | undefined;
}

/** Why a call was turned away; says nothing secret, so it may be logged. */
export type HookRejection =
  'secret malformed' | 'missing headers' | 'bad timestamp' | 'signature mismatch';

/**
 * The key inside `v1,whsec_<base64>`, as the Supabase dashboard shows it, or null when it is none.
 * What copying into an environment variable adds (spaces, quotes) is forgiven.
 */
function keyOf(secret: string): Buffer | null {
  const value = secret
    .replace(/["'\s]/g, '')
    .replace(/^v1,/, '')
    .replace(/^whsec_/, '');
  return BASE64.test(value) ? Buffer.from(value, 'base64') : null;
}

const hmac = (key: Buffer, id: string, timestamp: string, body: string): Buffer =>
  createHmac('sha256', key).update(`${id}.${timestamp}.${body}`).digest();

/** Every `v1,<base64>` of the header, which lists them with spaces between. */
const signaturesIn = (header: string): Buffer[] =>
  header
    .split(/\s+/)
    .filter((entry) => entry.startsWith('v1,'))
    .map((entry) => Buffer.from(entry.slice('v1,'.length), 'base64'));

/**
 * Whether Supabase signed this very body just now (Standard Webhooks, HMAC-SHA256). Null: it did.
 * `secret` may hold two secrets with `|` between them while one takes the place of the other.
 */
export function rejectionOf(
  secret: string,
  { id, timestamp, signature }: HookHeaders,
  body: string,
  now: Date,
): HookRejection | null {
  const keys = secret.split('|').map(keyOf);
  if (keys.includes(null)) return 'secret malformed';
  if (!id || !timestamp || !signature) return 'missing headers';
  const sent = Number(timestamp);
  if (!Number.isInteger(sent) || Math.abs(now.getTime() / 1000 - sent) > TOLERANCE_SECONDS) {
    return 'bad timestamp';
  }
  const given = signaturesIn(signature);
  const isSigned = keys.some((key) => {
    if (key === null) return false;
    const expected = hmac(key, id, timestamp, body);
    return given.some((each) => each.length === expected.length && timingSafeEqual(each, expected));
  });
  return isSigned ? null : 'signature mismatch';
}

/** Signs a body as Supabase does; for the tests. */
export function signHookBody(secret: string, id: string, timestamp: number, body: string): string {
  const key = keyOf(secret);
  if (key === null) throw new Error('malformed hook secret');
  return `v1,${hmac(key, id, String(timestamp), body).toString('base64')}`;
}
