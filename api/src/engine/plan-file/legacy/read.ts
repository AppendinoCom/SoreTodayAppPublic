/** Reading the loose JSON of a SoreToday v2 program: a field of another shape counts as absent. */
export type Entry = Record<string, unknown>;

export const isEntry = (value: unknown): value is Entry =>
  typeof value === 'object' && value !== null && !Array.isArray(value);

export const text = (value: unknown): string | undefined =>
  typeof value === 'string' ? value : undefined;

export const entries = (value: unknown): Entry[] =>
  Array.isArray(value) ? value.filter(isEntry) : [];

export const whole = (value: unknown): number | undefined =>
  typeof value === 'number' ? Math.trunc(value) : undefined;

/** The object without its undefined fields. */
export function present(fields: Record<string, unknown>): Record<string, unknown> {
  return Object.fromEntries(Object.entries(fields).filter(([, value]) => value !== undefined));
}

/** Name of an exercise entry; blank for one that lost it. */
export const nameOf = (entry: Entry): string => text(entry['exercise name']) ?? '';

export interface LegacyDay {
  name: string;
  entries: Entry[];
}

export interface LegacyWeek {
  label: string | undefined;
  note: string | undefined;
  days: LegacyDay[];
}

/**
 * The entries in the order of the number in their key (`Week 10`, `Day 2: Upper`). Exports that
 * went through the cloud lost the key order of the file, so the order has to come from the names;
 * it stays when a key has no number or two keys share one.
 */
function numbered(list: [string, unknown][], pattern: RegExp): [string, unknown][] {
  const numbers = list.map(([key]) => Number.parseInt(pattern.exec(key)?.[1] ?? '', 10));
  if (numbers.some(Number.isNaN) || new Set(numbers).size !== numbers.length) return list;
  return list
    .map((entry, index) => ({ entry, number: numbers[index]! }))
    .sort((a, b) => a.number - b.number)
    .map(({ entry }) => entry);
}

export function readWeeks(json: Entry): LegacyWeek[] {
  const weeks = isEntry(json['weeks']) ? Object.entries(json['weeks']) : [];
  return numbered(weeks, /(\d+)/).map(([, value]) => {
    const week = isEntry(value) ? value : {};
    const days = Object.entries(week).filter(([, day]) => Array.isArray(day));
    return {
      label: text(week['subtitle']),
      note: text(week['notes']),
      days: numbered(days, /^\s*Day\s*(\d+)/i).map(([name, day]) => ({
        name,
        entries: entries(day).filter((entry) => nameOf(entry) !== ''),
      })),
    };
  });
}
