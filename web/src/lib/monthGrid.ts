import { addDays, startOfWeek } from './format';

/** The first day of the month a day is in, `YYYY-MM-01`. */
export const monthOf = (day: string): string => `${day.slice(0, 7)}-01`;

/** The first day of the month `months` away. */
export function shiftMonth(month: string, months: number): string {
  const [year, m] = month.split('-').map(Number) as [number, number];
  const index = year * 12 + (m - 1) + months;
  return `${Math.floor(index / 12)}-${String((index % 12) + 1).padStart(2, '0')}-01`;
}

/**
 * The weeks a month calendar shows: Monday to Sunday, from the week of the 1st to the week of the
 * last day, so 4 to 6 weeks of 7 days.
 */
export function monthWeeks(month: string): string[][] {
  const last = addDays(shiftMonth(month, 1), -1);
  const weeks: string[][] = [];
  for (let monday = startOfWeek(month); monday <= last; monday = addDays(monday, 7)) {
    weeks.push(Array.from({ length: 7 }, (_, i) => addDays(monday, i)));
  }
  return weeks;
}
