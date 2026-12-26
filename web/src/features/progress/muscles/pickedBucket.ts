import type { DaySpan } from '../../../stats/opens';
import { bucketNames } from '../../../stats/period';

/** The week or month a muscle's page is narrowed to by `?in=<its first day>`. */
export interface PickedBucket extends DaySpan {
  index: number;
  /** "Dec 7 – Dec 13", "October 2026". */
  title: string;
}

/** Null without one, and once another period splits into other stretches. */
export function pickedBucket(
  buckets: readonly DaySpan[],
  asked: string | null,
): PickedBucket | null {
  const index = buckets.findIndex(({ from }) => from === asked);
  const bucket = buckets[index];
  return bucket ? { ...bucket, index, title: bucketNames(buckets)[index]?.title ?? '' } : null;
}

export const isIn = ({ from, to }: DaySpan, day: string): boolean => day >= from && day <= to;
