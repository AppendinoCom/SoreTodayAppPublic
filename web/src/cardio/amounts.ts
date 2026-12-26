import type { DistanceUnit } from '../prefs/appPrefs';

/** Reading, showing and stepping the time and the distance of a part. */

const METERS_IN: Record<DistanceUnit, number> = { km: 1000, mi: 1609.344 };

export const toMeters = (value: number, unit: DistanceUnit): number =>
  Math.round(value * METERS_IN[unit] * 100) / 100;

export const fromMeters = (meters: number, unit: DistanceUnit): number =>
  Math.round((meters / METERS_IN[unit]) * 100) / 100;

const decimal = (text: string): number | null => {
  const value = Number(text.trim().replace(',', '.'));
  return text.trim() !== '' && Number.isFinite(value) ? value : null;
};

/** A distance above zero as typed, a comma for the point too; null for anything else. */
export function parseDistance(text: string): number | null {
  const value = decimal(text.replace(/\s*(km|mi)\s*$/i, ''));
  return value === null || value <= 0 ? null : value;
}

/** Seconds of a time as typed: `45:00`, `1:05:00`, or a bare number of minutes. */
export function parseTime(text: string): number | null {
  const parts = text.trim().split(':');
  if (parts.length === 1) {
    const minutes = decimal(parts[0]!.replace(/\s*min\s*$/i, ''));
    return minutes === null || minutes <= 0 ? null : Math.round(minutes * 60);
  }
  if (parts.length > 3 || !parts.every((part) => /^\d{1,3}$/.test(part))) return null;
  const seconds = parts.reduce((sum, part) => sum * 60 + Number(part), 0);
  return seconds > 0 ? seconds : null;
}

const clamp = (value: number, { min, max }: { min: number; max: number }): number =>
  Math.min(max, Math.max(min, value));

/** To the next multiple of `size` up or down, so an odd value lands on a round one. */
const snap = (value: number, size: number, up: boolean): number =>
  up ? (Math.floor(value / size + 1e-9) + 1) * size : (Math.ceil(value / size - 1e-9) - 1) * size;

/** One step longer or shorter: seconds for a sprint, a minute for a long part, as in the app. */
export function stepSeconds(
  seconds: number,
  up: boolean,
  range: { min: number; max: number },
): number {
  const from = up ? seconds : seconds - 1;
  const size = from < 60 ? 5 : from < 300 ? 15 : 60;
  return clamp(snap(seconds, size, up), range);
}

/** One step farther or nearer, in the lifter's unit. */
export function stepDistance(
  value: number,
  up: boolean,
  range: { min: number; max: number },
): number {
  const from = up ? value : value - 0.001;
  const size = from < 1 ? 0.1 : from < 5 ? 0.25 : 0.5;
  return clamp(Math.round(snap(value, size, up) * 100) / 100, range);
}
