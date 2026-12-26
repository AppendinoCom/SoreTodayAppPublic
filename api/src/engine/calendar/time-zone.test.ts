import { describe, expect, it } from 'vitest';
import { isTimeZone, TimeZone, type WallTime } from './time-zone.js';

const utc = (zone: string, wall: WallTime) =>
  new Date(new TimeZone(zone).momentOf(wall)).toISOString().slice(0, 16);

describe('a time zone', () => {
  it('reads the clock on the wall, summer time included', () => {
    expect(utc('Europe/Bratislava', [2026, 0, 15, 18, 20, 0])).toBe('2026-01-15T17:20');
    expect(utc('Europe/Bratislava', [2026, 6, 15, 18, 20, 0])).toBe('2026-07-15T16:20');
    expect(utc('America/New_York', [2024, 2, 7, 18, 20, 0])).toBe('2024-03-07T23:20');
    expect(utc('Asia/Kathmandu', [2024, 2, 7, 18, 20, 0])).toBe('2024-03-07T12:35');
    expect(utc('Pacific/Kiritimati', [2024, 11, 31, 23, 0, 0])).toBe('2024-12-31T09:00');
  });

  it('takes the first of an hour that comes twice and goes on over one that is skipped', () => {
    expect(utc('Europe/Bratislava', [2026, 9, 25, 2, 30, 0])).toBe('2026-10-25T00:30');
    expect(utc('Europe/Bratislava', [2026, 2, 29, 2, 30, 0])).toBe('2026-03-29T01:30');
    expect(utc('Europe/Bratislava', [2026, 2, 29, 12, 0, 0])).toBe('2026-03-29T10:00');
    expect(utc('Europe/Bratislava', [2026, 9, 25, 12, 0, 0])).toBe('2026-10-25T11:00');
  });

  it('writes a moment on its wall', () => {
    const zone = new TimeZone('Europe/Bratislava');
    expect(zone.textAt(Date.UTC(2026, 6, 15, 22, 5, 7))).toBe('2026-07-16 00:05:07');
    expect(zone.textAt(Date.UTC(2026, 0, 15, 22, 5, 7))).toBe('2026-01-15 23:05:07');
  });

  it('is one the server knows', () => {
    expect(isTimeZone('Europe/Bratislava')).toBe(true);
    expect(isTimeZone('Mars/Olympus')).toBe(false);
  });
});
