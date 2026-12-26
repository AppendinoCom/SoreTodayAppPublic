import { createHash, randomBytes } from 'node:crypto';

/** No 0/O/1/I: a member reads their id aloud or types it from a message without guessing. */
const MEMBER_ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const MEMBER_CODE_LENGTH = 8;
const MEMBER_CODE_PATTERN = /^[A-HJ-NP-Z2-9]{8}$/;
const INVITE_PREFIX = 'sti_';

/** A fresh shareable member id: 8 characters, 40 bits of randomness. */
export function newMemberCode(): string {
  const bytes = randomBytes(MEMBER_CODE_LENGTH);
  let code = '';
  for (const byte of bytes) code += MEMBER_ALPHABET[byte % MEMBER_ALPHABET.length];
  return code;
}

/** Accepts lowercase, spaces or a dash between the two halves; null when it cannot be a member id. */
export function normalizeMemberCode(input: string): string | null {
  const code = input.replace(/[\s-]+/g, '').toUpperCase();
  return MEMBER_CODE_PATTERN.test(code) ? code : null;
}

export interface InviteToken {
  token: string;
  hash: string;
}

/** A fresh invite token (256 bits) and the SHA-256 the server stores instead of it. */
export function newInviteToken(): InviteToken {
  const token = `${INVITE_PREFIX}${randomBytes(32).toString('base64url')}`;
  return { token, hash: hashInviteToken(token) };
}

export function hashInviteToken(token: string): string {
  return createHash('sha256').update(token, 'utf8').digest('hex');
}
