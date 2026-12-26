import { describe, expect, it } from 'vitest';
import { rejectionOf, signHookBody } from './hook-signature.js';

const secretOf = (text: string) => `v1,whsec_${Buffer.from(text).toString('base64')}`;
const SECRET = secretOf('hook-secret');
const NOW = new Date('2026-12-24T10:00:00Z');
const AT = NOW.getTime() / 1000;
const BODY = '{"a":1}';

const signed = (timestamp = AT, secret = SECRET) => ({
  id: 'msg_1',
  timestamp: String(timestamp),
  signature: signHookBody(secret, 'msg_1', timestamp, BODY),
});

describe('the signature of a Supabase hook', () => {
  it('takes a body Supabase signed, also next to other signatures', () => {
    expect(rejectionOf(SECRET, signed(), BODY, NOW)).toBeNull();
    const both = { ...signed(), signature: `v1,AAAA ${signed().signature}` };
    expect(rejectionOf(SECRET, both, BODY, NOW)).toBeNull();
  });

  it('forgives what copying the secret added and knows two of them', () => {
    expect(rejectionOf(` "${SECRET}"\n`, signed(), BODY, NOW)).toBeNull();
    expect(rejectionOf(`${secretOf('new')}|${SECRET}`, signed(), BODY, NOW)).toBeNull();
  });

  it('turns away another body, another secret and a call without a signature', () => {
    expect(rejectionOf(SECRET, signed(), '{"a":2}', NOW)).toBe('signature mismatch');
    const other = signed(AT, secretOf('other'));
    expect(rejectionOf(SECRET, other, BODY, NOW)).toBe('signature mismatch');
    const none = { id: undefined, timestamp: undefined, signature: undefined };
    expect(rejectionOf(SECRET, none, BODY, NOW)).toBe('missing headers');
    expect(rejectionOf('not a secret!', signed(), BODY, NOW)).toBe('secret malformed');
  });

  it('turns away a call that is more than five minutes old or ahead', () => {
    expect(rejectionOf(SECRET, signed(AT - 299), BODY, NOW)).toBeNull();
    expect(rejectionOf(SECRET, signed(AT - 301), BODY, NOW)).toBe('bad timestamp');
    expect(rejectionOf(SECRET, signed(AT + 301), BODY, NOW)).toBe('bad timestamp');
    expect(rejectionOf(SECRET, { ...signed(), timestamp: 'x' }, BODY, NOW)).toBe('bad timestamp');
  });
});
