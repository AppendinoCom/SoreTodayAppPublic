import {
  CALENDAR_SETTINGS,
  calendarOf,
  type LifterCalendar,
} from '../engine/calendar/lifter-calendar.js';
import type { UserTransaction } from './user-scope.js';

/** The lifter's calendar from their synced settings (UTC and Monday when the app sent none). */
export async function readLifterCalendar(trx: UserTransaction): Promise<LifterCalendar> {
  const rows = await trx
    .selectFrom('settings')
    .select(['id', 'value'])
    .where('id', 'in', Object.values(CALENDAR_SETTINGS))
    .where('deleted_at', 'is', null)
    .execute();
  return calendarOf(new Map(rows.map((row) => [row.id, row.value as unknown])));
}
