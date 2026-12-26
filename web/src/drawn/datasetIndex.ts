import { useSyncExternalStore } from 'react';
import type { Drawable } from '../catalog/moves/motion';

/**
 * Which picture of the exercise dataset belongs to a library exercise. Written by
 * `scripts/exercise-pictures.mjs`; a build without that file has none.
 */
export interface DatasetIndex {
  /** The dataset's commit the pictures are taken from. */
  revision: string;
  /** File name without extension by library id. */
  stems: ReadonlyMap<string, string>;
}

/** The still and the animation of one exercise, by their addresses. */
export interface DatasetPicture {
  still: string;
  animation: string;
}

const REVISION = /^[0-9a-f]{40}$/;
const STEM = /^[0-9A-Za-z_-]{1,64}$/;

/** Reads the index; null for anything malformed. */
export function datasetIndexOf(json: unknown): DatasetIndex | null {
  if (typeof json !== 'object' || json === null) return null;
  const { revision, files } = json as { revision?: unknown; files?: unknown };
  if (typeof revision !== 'string' || !REVISION.test(revision)) return null;
  if (typeof files !== 'object' || files === null) return null;
  const stems = Object.entries(files).filter(
    (entry): entry is [string, string] => typeof entry[1] === 'string' && STEM.test(entry[1]),
  );
  return { revision, stems: new Map(stems) };
}

/**
 * The picture of an exercise; null where the dataset has none and for an exercise with a video,
 * whose still shows the exercise itself.
 */
export function pictureOf(
  exercise: Drawable | undefined,
  { revision, stems }: DatasetIndex,
): DatasetPicture | null {
  if (!exercise || exercise.movement_id === null || exercise.thumbnail_url !== null) return null;
  const stem = stems.get(exercise.movement_id);
  if (stem === undefined) return null;
  const folder = `https://cdn.jsdelivr.net/gh/hasaneyldrm/exercises-dataset@${revision}`;
  return { still: `${folder}/images/${stem}.jpg`, animation: `${folder}/videos/${stem}.gif` };
}

/** The file, where this build has one. */
const [load] = Object.values(
  import.meta.glob<unknown>('../../../app/assets/library/exercise_media.json', {
    import: 'default',
  }),
);

/** Undefined until it is loaded, null where there is none or it could not be. */
let index: DatasetIndex | null | undefined = load ? undefined : null;
let loading: Promise<void> | null = null;
const waiting = new Set<() => void>();

function settle(loaded: DatasetIndex | null) {
  index = loaded;
  waiting.forEach((tell) => tell());
}

function subscribe(tell: () => void) {
  waiting.add(tell);
  if (load && index === undefined)
    loading ??= load().then(
      (json) => settle(datasetIndexOf(json)),
      () => settle(null),
    );
  return () => {
    waiting.delete(tell);
  };
}

export const useDatasetIndex = (): DatasetIndex | null | undefined =>
  useSyncExternalStore(
    subscribe,
    () => index,
    () => null,
  );
