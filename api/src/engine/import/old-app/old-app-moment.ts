import type { TimeZone } from '../../calendar/time-zone.js';

/** A moment of the export, with the day its own text has. */
export interface OldAppMoment {
  at: number;
  /** `2026-01-05`. */
  day: string;
}

const WALL = /^\s*(\d{4})-(\d{2})-(\d{2})(?:[T ](\d{2}):(\d{2})(?::(\d{2})(?:\.\d+)?)?)?\s*$/;

/** Reads the old app's times. One without a zone was the clock of the phone, so the lifter's. */
export function momentReader(zone: TimeZone): (value: unknown) => OldAppMoment | null {
  return (value) => {
    if (typeof value !== 'string') return null;
    const wall = WALL.exec(value);
    if (wall !== null) {
      const [year, month, day, hour, minute, second] = wall
        .slice(1)
        .map((part) => Number(part ?? 0)) as [number, number, number, number, number, number];
      const at = zone.momentOf([year, month - 1, day, hour, minute, second]);
      return Number.isNaN(at) ? null : { at, day: value.trim().slice(0, 10) };
    }
    const at = Date.parse(value);
    return Number.isNaN(at) ? null : { at, day: new Date(at).toISOString().slice(0, 10) };
  };
}

export type ReadMoment = ReturnType<typeof momentReader>;

export const textOf = (at: number): string => new Date(at).toISOString();
