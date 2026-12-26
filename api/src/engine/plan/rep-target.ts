/** How many repetitions a planned set asks for (the app's `RepTarget`). */

export interface RepRange {
  min: number;
  max: number;
}

/** A number or a range (`8`, `8-10`); null for words such as `AMRAP`, and without a target. */
export function repRangeOf(reps: unknown): RepRange | null {
  const [, low, high] =
    /^(\d+)(?:-(\d+))?$/.exec(typeof reps === 'string' ? reps.trim() : '') ?? [];
  if (low === undefined) return null;
  const range = { min: Number(low), max: Number(high ?? low) };
  return range.min <= range.max ? range : null;
}

export const sameRange = (a: RepRange | null, b: RepRange | null): boolean =>
  a?.min === b?.min && a?.max === b?.max;
