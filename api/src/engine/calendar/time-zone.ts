/** The clock on the wall of a time zone, as `Date.UTC` takes it (months from 0). */
export type WallTime = readonly [
  year: number,
  month: number,
  day: number,
  hour: number,
  minute: number,
  second: number,
];

const QUARTER = 15 * 60_000;
const DAY = 24 * 60 * 60_000;

export const isTimeZone = (name: string): boolean => {
  try {
    new Intl.DateTimeFormat('en', { timeZone: name });
    return true;
  } catch {
    return false;
  }
};

/** Between moments and the wall clock of one IANA time zone, summer time included. */
export class TimeZone {
  private readonly format: Intl.DateTimeFormat;
  /** Offsets change on a quarter of an hour, so one look a quarter is enough. */
  private readonly offsets = new Map<number, number>();

  constructor(name: string) {
    this.format = new Intl.DateTimeFormat('en-US', {
      timeZone: name,
      hourCycle: 'h23',
      year: 'numeric',
      month: 'numeric',
      day: 'numeric',
      hour: 'numeric',
      minute: 'numeric',
      second: 'numeric',
      era: 'short',
    });
  }

  /** Milliseconds the wall clock is ahead of UTC at `moment`. */
  offsetAt(moment: number): number {
    const quarter = Math.floor(moment / QUARTER);
    const known = this.offsets.get(quarter);
    if (known !== undefined) return known;
    const at = quarter * QUARTER;
    const parts = new Map(this.format.formatToParts(at).map(({ type, value }) => [type, value]));
    const part = (type: Intl.DateTimeFormatPartTypes) => Number(parts.get(type));
    const year = parts.get('era') === 'BC' ? 1 - part('year') : part('year');
    const wall = new Date(0);
    wall.setUTCFullYear(year, part('month') - 1, part('day'));
    wall.setUTCHours(part('hour'), part('minute'), part('second'));
    const offset = wall.getTime() - at;
    this.offsets.set(quarter, offset);
    return offset;
  }

  /**
   * The moment the wall clock shows `wall`. Of an hour that comes twice the first one, and an hour
   * that is skipped goes on from the time before it, as a phone reads its own clock.
   */
  momentOf(wall: WallTime): number {
    const [year, month, day, hour, minute, second] = wall;
    const shown = new Date(0);
    shown.setUTCFullYear(year, month, day);
    shown.setUTCHours(hour, minute, second);
    const at = shown.getTime();
    const before = this.offsetAt(at - DAY);
    const after = this.offsetAt(at + DAY);
    if (this.offsetAt(at - before) !== before && this.offsetAt(at - after) === after)
      return at - after;
    return at - before;
  }

  /** The wall clock at `moment`, `2026-03-07 18:20:05`. */
  textAt(moment: number): string {
    return new Date(moment + this.offsetAt(moment)).toISOString().slice(0, 19).replace('T', ' ');
  }
}
