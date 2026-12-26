import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import {
  calendarOf,
  CALENDAR_SETTINGS,
  dayBeginsAt,
  localDay,
  localWeekStart,
  UTC_CALENDAR,
} from '../../engine/calendar/lifter-calendar.js';

interface Case {
  name: string;
  moment: string;
  utcOffsetMinutes: number;
  firstWeekday: number;
  day: string;
  weekStart: string;
}

const shared = JSON.parse(
  readFileSync(new URL('../../../../fixtures/lifter-calendar.json', import.meta.url), 'utf8'),
) as { cases: Case[] };

describe('the lifter calendar, as the app counts it (fixtures/lifter-calendar.json)', () => {
  for (const c of shared.cases)
    it(c.name, () => {
      const calendar = { utcOffsetMinutes: c.utcOffsetMinutes, firstWeekday: c.firstWeekday };
      expect(localDay(c.moment, calendar)).toBe(c.day);
      expect(localWeekStart(c.day, calendar)).toBe(c.weekStart);
    });
});

describe('calendarOf', () => {
  it('reads the two settings and keeps the default for a missing or odd one', () => {
    const settings = new Map<string, unknown>([
      [CALENDAR_SETTINGS.utcOffsetMinutes, 60],
      [CALENDAR_SETTINGS.firstWeekday, 9],
    ]);
    expect(calendarOf(settings)).toEqual({ utcOffsetMinutes: 60, firstWeekday: 1 });
    expect(calendarOf(new Map())).toEqual(UTC_CALENDAR);
    expect(calendarOf(new Map([[CALENDAR_SETTINGS.utcOffsetMinutes, 'x']]))).toEqual(UTC_CALENDAR);
  });

  it('starts a day at its UTC moment', () => {
    expect(dayBeginsAt('2026-12-21', { utcOffsetMinutes: 60, firstWeekday: 1 })).toBe(
      '2026-12-20T23:00:00.000Z',
    );
  });
});
