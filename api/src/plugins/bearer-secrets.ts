import { createHash, randomBytes, timingSafeEqual } from 'node:crypto';

/**
 * A bearer secret of this server: `<tag>_<12 hex>_<43 base64url>`. The first two parts are its
 * visible prefix, unique, used to find it and to show it in lists; the rest is 256 random bits.
 * Only a SHA-256 hash is stored: a secret this random needs no slow hash.
 */
export interface BearerSecret {
  secret: string;
  prefix: string;
  hash: string;
}

/** What a secret is for, the tag it starts with: `stk` is an API key, `sta` an app's access token. */
export type SecretTag = `st${string}`;

export function hashSecret(secret: string): string {
  return createHash('sha256').update(secret).digest('hex');
}

export function newSecret(
  tag: SecretTag,
  random: (size: number) => Buffer = randomBytes,
): BearerSecret {
  const prefix = `${tag}_${random(6).toString('hex')}`;
  const secret = `${prefix}_${random(32).toString('base64url')}`;
  return { secret, prefix, hash: hashSecret(secret) };
}

/** The visible prefix of a secret with this tag, or null when it is not shaped like one. */
export function secretPrefix(tag: SecretTag, secret: string): string | null {
  const match = /^(st[a-z]{1,2}_[0-9a-f]{12})_[A-Za-z0-9_-]{43}$/.exec(secret);
  const prefix = match?.[1];
  return prefix !== undefined && prefix.startsWith(`${tag}_`) ? prefix : null;
}

/** Compares hashes in constant time. */
export function sameHash(a: string, b: string): boolean {
  const left = Buffer.from(a, 'hex');
  const right = Buffer.from(b, 'hex');
  return left.length === right.length && timingSafeEqual(left, right);
}
