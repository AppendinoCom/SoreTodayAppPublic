import { randomBytes } from 'node:crypto';

/** Letters and digits that cannot be mistaken for one another (no l, o, 0, 1): 32 of them. */
const ALPHABET = 'abcdefghijkmnpqrstuvwxyz23456789';

/** A random public slug of 10 characters, 50 bits (ADR 0004). */
export function newSlug(): string {
  return [...randomBytes(10)].map((byte) => ALPHABET[byte % ALPHABET.length]).join('');
}

/** Whether `value` can be a slug; anything else is not looked up at all. */
export const isSlug = (value: string): boolean => /^[a-z2-9]{10}$/.test(value);
