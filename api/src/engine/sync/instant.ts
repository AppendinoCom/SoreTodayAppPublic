/**
 * A moment as text of one fixed shape, `2026-12-05T10:00:00.123456Z`: UTC with six fraction digits.
 * Devices write microseconds, which a JavaScript `Date` cannot hold; in this shape two moments
 * compare as plain strings and nothing is lost on the way through.
 */
export type Instant = string & { readonly __instant: unique symbol };

const ISO =
  /^(\d{4})-(\d{2})-(\d{2})[T ](\d{2}):(\d{2}):(\d{2})(?:\.(\d{1,9}))?(Z|[+-]\d{2}(?::?\d{2})?)$/;

const pad = (value: number, width: number): string => String(value).padStart(width, '0');

function offsetMinutes(zone: string): number {
  if (zone === 'Z') return 0;
  const sign = zone.startsWith('-') ? -1 : 1;
  const digits = zone.slice(1).replace(':', '');
  return sign * (Number(digits.slice(0, 2)) * 60 + Number(digits.slice(2, 4) || '0'));
}

/**
 * Reads an ISO 8601 moment with `Z` or an offset (the `T` may be a space, as Postgres writes it)
 * and returns it in the fixed shape; `null` when the text is not such a moment.
 */
export function parseInstant(text: string): Instant | null {
  const match = ISO.exec(text);
  if (match === null) return null;
  const [, year, month, day, hour, minute, second, fraction = '', zone = 'Z'] = match;
  const numbers = [year, month, day, hour, minute, second].map(Number) as [
    number,
    number,
    number,
    number,
    number,
    number,
  ];
  const utc = Date.UTC(numbers[0], numbers[1] - 1, numbers[2], numbers[3], numbers[4], numbers[5]);
  const date = new Date(utc);
  // Date.UTC rolls an impossible day or hour over instead of refusing it.
  if (date.getUTCDate() !== numbers[2] || date.getUTCHours() !== numbers[3]) return null;
  if (numbers[4] > 59 || numbers[5] > 59) return null;
  const shifted = new Date(utc - offsetMinutes(zone) * 60_000);
  const micros = fraction.padEnd(6, '0').slice(0, 6);
  return `${shifted.toISOString().slice(0, 19)}.${micros}Z` as Instant;
}

/** The moment of a `Date`, which knows milliseconds only. */
export function instantOf(date: Date): Instant {
  const iso = date.toISOString();
  return `${iso.slice(0, 19)}.${pad(date.getUTCMilliseconds(), 3)}000Z` as Instant;
}

/** One microsecond after a moment. */
export function nextMicrosecond(instant: Instant): Instant {
  const micros = Number(instant.slice(20, 26));
  if (micros < 999_999) return `${instant.slice(0, 20)}${pad(micros + 1, 6)}Z` as Instant;
  const next = new Date(Date.parse(`${instant.slice(0, 19)}Z`) + 1000);
  return `${next.toISOString().slice(0, 19)}.000000Z` as Instant;
}

/** The later of two moments. */
export function later(a: Instant, b: Instant): Instant {
  return a >= b ? a : b;
}

/** The earlier of two moments. */
export function earlier(a: Instant, b: Instant): Instant {
  return a <= b ? a : b;
}

/**
 * The way the app writes a moment in its files: three fraction digits, or six when it has
 * microseconds.
 */
export function compactInstant(instant: Instant): string {
  return instant.endsWith('000Z') ? `${instant.slice(0, 23)}Z` : instant;
}
