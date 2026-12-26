import type { RecordKind } from '../../../api/types';
import { bestSetOf, isDoneWarmup, isWorkSet, type BestSet, type SharedSet } from './bestSet';

/** What the image of a finished workout shows, as values (the app's `buildShareCard`). */

/** The shapes the image comes in, in pixels, and how many exercise lines each has room for. */
export const SHARE_FORMATS = {
  /** For a feed. */
  square: { width: 1080, height: 1080, maxRows: 5 },
  /** For a story. */
  story: { width: 1080, height: 1920, maxRows: 7 },
} as const;
export type ShareFormat = keyof typeof SHARE_FORMATS;

export interface ShareOptions {
  format: ShareFormat;
  /** No weight anywhere: no volume, no loads, no body weight. */
  hideWeights: boolean;
  hideBodyWeight: boolean;
}

export interface SharedExercise {
  exercise_id: string;
  sets: readonly SharedSet[];
}

export interface ShareRow {
  exerciseId: string;
  /** Work sets; warm-ups when the workout had nothing else. */
  sets: number;
  isWarmup: boolean;
  best: BestSet | null;
  records: RecordKind[];
}

export interface ShareCard {
  /** Null when hidden or when nothing was lifted. */
  volume: number | null;
  /** The distance of the cardio done; null without any. */
  meters: number | null;
  /** Kilograms at the last weigh-in; null without one or when hidden. */
  bodyWeight: number | null;
  recordCount: number;
  rows: ShareRow[];
  /** Exercises left out for room. */
  more: number;
}

export interface ShareSource {
  exercises: readonly SharedExercise[];
  records: ReadonlyMap<string, RecordKind[]>;
  /** The exercises logged by distance. */
  distanceIds: ReadonlySet<string>;
  bodyWeight: number | null;
}

function workRow({ exercise_id: id, sets }: SharedExercise, source: ShareSource, hide: boolean) {
  const best = bestSetOf(sets, { byDistance: source.distanceIds.has(id), hideWeights: hide });
  const count = sets.filter(isWorkSet).length;
  if (best === null && count === 0) return [];
  const records = source.records.get(id) ?? [];
  return [{ exerciseId: id, sets: count, isWarmup: false, best, records }];
}

function warmupRow({ exercise_id: id, sets }: SharedExercise, hide: boolean) {
  const count = sets.filter(isDoneWarmup).length;
  if (count === 0) return [];
  const best = bestSetOf(sets, { byDistance: false, hideWeights: hide, warmups: true });
  return [{ exerciseId: id, sets: count, isWarmup: true, best, records: [] }];
}

/**
 * All the rows when they fit; otherwise one line is kept for "and more" and the rest go to the
 * exercises with records first, then to the earliest, in the order they were trained.
 */
function fitting(rows: ShareRow[], maxRows: number): ShareRow[] {
  if (rows.length <= maxRows) return rows;
  const kept = [...rows]
    .sort((a, b) => Number(a.records.length === 0) - Number(b.records.length === 0))
    .slice(0, maxRows - 1);
  return rows.filter((row) => kept.includes(row));
}

const volumeOf = (sets: readonly SharedSet[]): number =>
  sets
    .filter(isWorkSet)
    .reduce((sum, { weight, reps }) => sum + Math.max(0, weight ?? 0) * Math.max(0, reps ?? 0), 0);

export function buildShareCard(source: ShareSource, options: ShareOptions): ShareCard {
  const { exercises } = source;
  const { hideWeights, hideBodyWeight, format } = options;
  const worked = exercises.flatMap((exercise) => workRow(exercise, source, hideWeights));
  // A workout of warm-ups alone still says what was done.
  const all =
    worked.length > 0 ? worked : exercises.flatMap((exercise) => warmupRow(exercise, hideWeights));
  const rows = fitting(all, SHARE_FORMATS[format].maxRows);
  const volume = volumeOf(exercises.flatMap(({ sets }) => sets));
  const meters = all.reduce(
    (sum, { best }) => sum + (best?.kind === 'cardio' ? best.meters : 0),
    0,
  );
  return {
    volume: hideWeights || volume <= 0 ? null : volume,
    meters: meters > 0 ? meters : null,
    bodyWeight: hideWeights || hideBodyWeight ? null : source.bodyWeight,
    recordCount: all.reduce((count, { records }) => count + records.length, 0),
    rows,
    more: all.length - rows.length,
  };
}
