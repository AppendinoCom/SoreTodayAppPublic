import { describe, expect, it } from 'vitest';
import {
  hashInviteToken,
  newInviteToken,
  newMemberCode,
  normalizeMemberCode,
} from './coaching.codes.js';

describe('coaching codes', () => {
  it('makes member ids without ambiguous characters and normalizes what people type', () => {
    for (let i = 0; i < 50; i++) expect(newMemberCode()).toMatch(/^[A-HJ-NP-Z2-9]{8}$/);
    expect(normalizeMemberCode('abcd-efgh')).toBe('ABCDEFGH');
    expect(normalizeMemberCode(' ab cd ef gh ')).toBe('ABCDEFGH');
    expect(normalizeMemberCode('ABCD-EFG0')).toBeNull();
    expect(normalizeMemberCode('short')).toBeNull();
  });

  it('makes high-entropy invite tokens and stores only their SHA-256', () => {
    const first = newInviteToken();
    const second = newInviteToken();
    expect(first.token).toMatch(/^sti_[A-Za-z0-9_-]{43}$/);
    expect(first.hash).toMatch(/^[0-9a-f]{64}$/);
    expect(first.token).not.toBe(second.token);
    expect(first.hash).not.toBe(second.hash);
    expect(hashInviteToken(first.token)).toBe(first.hash);
  });
});
