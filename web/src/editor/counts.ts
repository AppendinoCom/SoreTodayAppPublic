/** A typed whole number from `min` to `max`; null for anything else. */
export function countIn(typed: string, min: number, max: number): number | null {
  const count = typed.trim() === '' ? NaN : Number(typed);
  return Number.isInteger(count) && count >= min && count <= max ? count : null;
}
