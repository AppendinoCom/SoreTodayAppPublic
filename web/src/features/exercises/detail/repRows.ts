import type { ExerciseProgress } from '../../../api/types';
import { oneRepMaxOf } from '../../../stats/oneRepMax';

type RepRecord = ExerciseProgress['rep_records'][number];

export interface RepRow {
  /** "1–10", or "11" for one count of its own. */
  reps: string;
  record: RepRecord;
}

const isSameSet = (a: RepRecord, b: RepRecord) =>
  a.workout_id === b.workout_id && a.weight === b.weight && a.set_reps === b.set_reps;

/** The rep records with the counts one set holds together in one row. */
export function repRows(records: readonly RepRecord[]): RepRow[] {
  const runs: RepRecord[][] = [];
  for (const record of records) {
    const run = runs.at(-1);
    if (run?.[0] && isSameSet(run[0], record)) run.push(record);
    else runs.push([record]);
  }
  return runs.flatMap((run) => {
    const first = run[0];
    const last = run.at(-1);
    if (!first || !last) return [];
    const reps = first === last ? `${first.reps}` : `${first.reps}\u2013${last.reps}`;
    return [{ reps, record: first }];
  });
}

/** The set that stands for the highest estimated max, of those an estimate can be made from. */
export function bestForMax(records: readonly RepRecord[]): RepRecord | undefined {
  const maxOf = ({ weight, set_reps: reps }: RepRecord) => oneRepMaxOf(weight, reps) ?? 0;
  const best = records.reduce<RepRecord | undefined>(
    (top, record) => (top && maxOf(top) >= maxOf(record) ? top : record),
    undefined,
  );
  return best && maxOf(best) > 0 ? best : undefined;
}
