import type { WellnessDay } from '../api/types';
import { t, tc } from '../text/text';

/** The stages of a measured night, drawn as in the app (sleep_stages.dart). */

export type Night = NonNullable<WellnessDay['values']['sleep']>;

export type StageKind = 'awake' | 'rem' | 'light' | 'deep';

export const STAGE_COLORS: Record<StageKind, string> = {
  awake: 'var(--am)',
  rem: 'var(--bl)',
  light: 'color-mix(in srgb, var(--bl) 40%, var(--card))',
  deep: 'var(--pu)',
};

export const STAGE_NAMES: Record<StageKind, string> = {
  awake: t('Awake'),
  rem: t('REM'),
  light: tc('sleep', 'Light'),
  deep: tc('sleep', 'Deep'),
};

export interface StageBlock {
  kind: StageKind;
  /** Minutes after the night began. */
  from: number;
  minutes: number;
}

const isSegment = (item: unknown): item is ['deep' | 'rem' | 'light', number, number] =>
  Array.isArray(item) &&
  (item[0] === 'deep' || item[0] === 'rem' || item[0] === 'light') &&
  typeof item[1] === 'number' &&
  typeof item[2] === 'number';

/** The night from end to end; the time between its stored stages is awake. */
export function stageBlocks(night: Night): StageBlock[] {
  const total = night.inBedMinutes ?? 0;
  const stored: unknown = night.stages;
  const segments = Array.isArray(stored) ? stored.filter(isSegment) : [];
  if (segments.length === 0 || total <= 0) return [];
  const blocks: StageBlock[] = [];
  let cursor = 0;
  for (const [kind, from, minutes] of segments) {
    if (from > cursor) blocks.push({ kind: 'awake', from: cursor, minutes: from - cursor });
    blocks.push({ kind, from, minutes });
    cursor = from + minutes;
  }
  if (cursor < total) blocks.push({ kind: 'awake', from: cursor, minutes: total - cursor });
  return blocks;
}

/** The minutes of each stage, those with none left out; empty for a night without stages. */
export function stageMinutes(night: Night): { kind: StageKind; minutes: number }[] {
  if (night.hasStages === false) return [];
  const all: { kind: StageKind; minutes: number }[] = [
    { kind: 'deep', minutes: night.deepMinutes ?? 0 },
    { kind: 'rem', minutes: night.remMinutes ?? 0 },
    { kind: 'light', minutes: night.lightMinutes ?? 0 },
    { kind: 'awake', minutes: night.awakeMinutes ?? 0 },
  ];
  const found = all.filter(({ minutes }) => minutes > 0);
  return found.some(({ kind }) => kind !== 'awake') ? found : [];
}
