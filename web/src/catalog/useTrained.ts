import { useMemo } from 'react';
import type { ExercisesOverTime } from '../api/types';
import { DEFAULT_PERIOD, periodQuery } from '../stats/period';
import { useStats } from '../stats/useStats';

/** When each exercise was trained last, by its id; empty until it is known. */
export function useTrained(enabled = true): ReadonlyMap<string, string> {
  // Any period lists every exercise ever trained; this one is likely to be there already.
  const { data } = useStats<ExercisesOverTime>(
    '/v1/stats/exercises',
    periodQuery(DEFAULT_PERIOD),
    enabled,
  );
  return useMemo(
    () => new Map((data?.exercises ?? []).map((row) => [row.exercise_id, row.last_at])),
    [data],
  );
}
