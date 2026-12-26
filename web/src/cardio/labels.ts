import type { GuidedResult } from '../api/types';
import { formatClock } from '../lib/format';
import type { CardioBlock, CardioSession, CardioTemplate, NewBlock, PartKind } from './types';
import { t, tc } from '../text/text';

/** The words of a cardio session, the app's own (app/lib/l10n/app_en.arb). */

export const TEMPLATE_LABEL: Record<CardioTemplate, string> = {
  easy: t('Easy'),
  fatBurn: t('Fat burn'),
  tempo: t('Tempo'),
  intervals: t('Intervals'),
  hiit: 'HIIT',
  runWalk: t('Run/walk'),
  custom: t('Custom'),
};

/** What a guided session is for. */
export const INTENT_LABEL: Record<GuidedResult['intent'], string> = {
  fatBurn: t('Fat burn'),
  endurance: t('Endurance'),
  tempo: t('Tempo'),
  intervals: t('Intervals'),
};

/** "Fat burn: 9 of 10 min in range": how a guided session kept to the zones it asked for. */
export function inRangeText({ intent, ...seconds }: GuidedResult): string {
  const [inRange, measured] = [seconds.in_range_seconds, seconds.measured_seconds].map((each) =>
    Math.round(each / 60),
  );
  return t('{goal}: {inRange} of {measured} min in range', {
    goal: INTENT_LABEL[intent],
    inRange,
    measured,
  });
}

export const TYPE_LABEL: Record<CardioSession['type'], string> = {
  easy: t('Easy'),
  long: tc('session', 'Long'),
  tempo: t('Tempo'),
  intervals: t('Intervals'),
  hills: t('Hills'),
  hiit: 'HIIT',
  recoveryWalk: t('Recovery walk'),
  runWalk: t('Run/walk'),
};

export const PART_LABEL: Record<PartKind, string> = {
  warmup: t('Warm-up'),
  steady: t('Steady'),
  work: tc('interval', 'Work'),
  recovery: tc('pause', 'Rest'),
  cooldown: t('Cool-down'),
};

export const NEW_BLOCK_LABEL: Record<NewBlock, string> = {
  warmup: t('Warm-up'),
  steady: t('Steady'),
  intervals: t('Interval set'),
  cooldown: t('Cool-down'),
};

/** The colour of a part in the shape of a session, the app's `segmentColor`. */
export const PART_COLOR: Record<PartKind, string> = {
  warmup: 'bg-bl',
  steady: 'bg-gr',
  work: 'bg-rd',
  recovery: 'bg-am',
  cooldown: 'bg-bl',
};

export const zoneLabel = (from: number, to: number): string =>
  from === to ? t('Zone {zone}', { zone: from }) : t('Zones {from}–{to}', { from, to });

/** The beats per minute of a target, by the lifter's own zones: `133–145 bpm`. */
export function bpmLabel(from: number, to: number, bounds: readonly number[] | null): string {
  if (bounds === null) return '';
  const low = from === 1 ? null : bounds[from - 2]!;
  const high = to === 5 ? null : bounds[to - 1]! - 1;
  if (low === null) return high === null ? '' : t('Up to {highest} bpm', { highest: high });
  return high === null
    ? t('{lowest} bpm and up', { lowest: low })
    : t('{low}–{high} bpm', { low, high });
}

/** The talk test, for a lifter whose zones are not known in beats (the app's `talkLevelOf`). */
export function talkLabel(zone: number): string {
  if (zone <= 2) return t('You can speak in full sentences');
  if (zone === 3) return t('You can speak in short sentences');
  return zone === 4 ? t('Only a few words at a time') : t('Too hard to talk');
}

/** `Zone 2 · 120–139 bpm`, or how hard it is to talk in the highest zone of the target. */
export const zoneTarget = (from: number, to: number, bounds: readonly number[] | null): string =>
  [zoneLabel(from, to), bounds === null ? talkLabel(to) : bpmLabel(from, to, bounds)]
    .filter(Boolean)
    .join(' · ');

export const partKindOf = (block: CardioBlock): PartKind =>
  block.type === 'step' ? ((block.part.cardio.kind ?? 'steady') as PartKind) : 'work';

/** `Steady`, `8 × 0:30 / 0:30`: what a block is called where it has one line. */
export function blockTitle(block: CardioBlock): string {
  if (block.type === 'step') return PART_LABEL[partKindOf(block)] ?? PART_LABEL.steady;
  const clock = (seconds?: number) => formatClock(seconds ?? 0);
  return `${block.rounds} × ${clock(block.work.seconds)} / ${clock(block.rest.seconds)}`;
}
