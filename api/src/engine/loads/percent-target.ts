/**
 * How heavy a planned set is as a share of a one-rep max (the app's `PercentTarget`): `75` or a
 * range, `75-80`. Over 100 is allowed, as for negatives. The JSON form is always the label.
 */
export interface PercentTarget {
  min: number;
  max: number;
}

const FORM = /^(\d{1,3}(?:[.,]\d+)?)(?:[-–](\d{1,3}(?:[.,]\d+)?))?$/;
const LABEL = /^\d{1,3}(\.\d+)?(-\d{1,3}(\.\d+)?)?$/;

const numberOf = (text: string): number => Number(text.replaceAll(',', '.'));

/**
 * What a plan says, read as widely as the app reads it (`72,5`, `75 %`, `75–80%`, a number); null
 * for anything that is no percentage, which then counts as none.
 */
export function percentOf(value: unknown): PercentTarget | null {
  if (typeof value !== 'string' && typeof value !== 'number') return null;
  const match = FORM.exec(String(value).replaceAll(/[\s%]/g, ''));
  if (match === null) return null;
  const from = numberOf(match[1]!);
  const to = match[2] === undefined ? from : numberOf(match[2]);
  if (from <= 0 || to <= 0) return null;
  return { min: Math.min(from, to), max: Math.max(from, to) };
}

/** `75`, `72.5` or `75-80`. */
export const percentLabel = ({ min, max }: PercentTarget): string =>
  min === max ? String(min) : `${min}-${max}`;

/** Whether a value is written the one way a plan writes a percentage. */
export function isPercentLabel(value: unknown): value is string {
  if (typeof value !== 'string' || !LABEL.test(value)) return false;
  const [from, to] = value.split('-').map(Number);
  return from! > 0 && (to === undefined || to >= from!);
}
