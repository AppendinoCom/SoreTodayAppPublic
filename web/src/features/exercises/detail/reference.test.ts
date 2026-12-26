import { describe, expect, it } from 'vitest';
import { referenceStart } from './reference';

const sessions = ['2026-12-20T09:00:00Z', '2026-12-10T09:00:00Z', '2026-12-01T09:00:00Z'].map(
  (started_at) => ({ started_at }),
);
const startOf = (from: string) => referenceStart(sessions, from)?.started_at ?? null;

describe('the workout an exercise counts from', () => {
  it('is the one started at the reference', () => {
    expect(startOf('2026-12-10T09:00:00.000000Z')).toBe('2026-12-10T09:00:00Z');
  });

  it('is the one in progress when the reference was set', () => {
    expect(startOf('2026-12-10T09:40:00Z')).toBe('2026-12-10T09:00:00Z');
    expect(startOf('2026-12-23T09:00:00Z')).toBe('2026-12-20T09:00:00Z');
  });

  it('is none when every workout is later', () => {
    expect(startOf('2026-11-30T09:00:00Z')).toBeNull();
  });
});
