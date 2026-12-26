import { describe, expect, it } from 'vitest';
import { accountDeletedText, storedHistoryText, storedWellnessText } from './deleteText';

describe('how deleting the account went', () => {
  it('says when the sign-in is still there, and who removes it', () => {
    expect(accountDeletedText({ deleted_rows: 12, auth_user: 'deleted' })).toBe('Account deleted');
    for (const auth_user of ['not_configured', 'failed'] as const) {
      const text = accountDeletedText({ deleted_rows: 12, auth_user });
      expect(text).toContain('could not be deleted: write to contact@soretoday.app');
    }
  });
});

describe('what a deletion takes', () => {
  it('counts the workouts with their sets', () => {
    expect(storedHistoryText(0, 0)).toBe('Nothing stored');
    expect(storedHistoryText(1, 12)).toBe('1 workout and 12 sets stored');
    expect(storedHistoryText(1248, 29_016)).toBe('1,248 workouts and 29,016 sets stored');
  });

  it('counts the days and the check-ins, or the one there is', () => {
    expect(storedWellnessText(0, 0)).toBe('Nothing stored');
    expect(storedWellnessText(90, 0)).toBe('90 days stored');
    expect(storedWellnessText(0, 1)).toBe('1 check-in stored');
    expect(storedWellnessText(90, 30)).toBe('90 days and 30 check-ins stored');
  });
});
