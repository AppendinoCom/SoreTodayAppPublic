/**
 * The lifter's calendar: where their days and weeks begin. The app syncs it as two settings
 * (`calendar.utcOffsetMinutes`, `calendar.firstWeekday`), so the API counts a late workout on the
 * same day and in the same week as the lifter's phone does. Without them the API counts in UTC
 * with weeks from Monday.
 */
export interface LifterCalendar {
  /** Minutes east of UTC, the phone's offset when it last synced (CET: 60). */
  utcOffsetMinutes: number;
  /** The first day of the week, ISO numbering: 1 Monday … 7 Sunday. */
  firstWeekday: number;
}

export const UTC_CALENDAR: LifterCalendar = { utcOffsetMinutes: 0, firstWeekday: 1 };

/** The synced settings that hold the calendar. */
export const CALENDAR_SETTINGS = {
  utcOffsetMinutes: 'calendar.utcOffsetMinutes',
  firstWeekday: 'calendar.firstWeekday',
} as const;

const MAX_OFFSET = 14 * 60;

/** The calendar from the two settings' values; a missing or odd value keeps the default. */
export function calendarOf(settings: ReadonlyMap<string, unknown>): LifterCalendar {
  const offset = settings.get(CALENDAR_SETTINGS.utcOffsetMinutes);
  const first = settings.get(CALENDAR_SETTINGS.firstWeekday);
  return {
    utcOffsetMinutes:
      typeof offset === 'number' && Number.isInteger(offset) && Math.abs(offset) <= MAX_OFFSET
        ? offset
        : UTC_CALENDAR.utcOffsetMinutes,
    firstWeekday:
      typeof first === 'number' && Number.isInteger(first) && first >= 1 && first <= 7
        ? first
        : UTC_CALENDAR.firstWeekday,
  };
}

/** The lifter's calendar day of an ISO moment, `2026-12-21`. */
export function localDay(moment: string | Date, calendar: LifterCalendar): string {
  const at = typeof moment === 'string' ? new Date(moment) : moment;
  return new Date(at.getTime() + calendar.utcOffsetMinutes * 60_000).toISOString().slice(0, 10);
}

/** The first day of the lifter's week that holds `day`. */
export function localWeekStart(day: string, calendar: LifterCalendar): string {
  const date = new Date(`${day}T00:00:00Z`);
  const iso = date.getUTCDay() === 0 ? 7 : date.getUTCDay();
  date.setUTCDate(date.getUTCDate() - ((iso - calendar.firstWeekday + 7) % 7));
  return date.toISOString().slice(0, 10);
}

/** The UTC moment the lifter's `day` begins, ISO. */
export function dayBeginsAt(day: string, calendar: LifterCalendar): string {
  return new Date(
    Date.parse(`${day}T00:00:00Z`) - calendar.utcOffsetMinutes * 60_000,
  ).toISOString();
}
