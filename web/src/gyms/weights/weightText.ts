import type { GymWeights } from '../../api/types';
import type { WeightUnit } from '../../prefs/appPrefs';
import type { WeightKind } from '../equipment';
import { shownBandLabels } from './gymBands';
import type { Stack } from './loadedWeights';
import {
  kettlebellTotal,
  plainWeight,
  shownWeight,
  tickedWeights,
  type ListKind,
  type UsualWeights,
} from './weightLists';
import { t } from '../../text/text';

/** What a gym says about its weights, in the app's words (`weightKindSummary`). */

export const WEIGHT_KIND_LABEL: Record<WeightKind, string> = {
  dumbbells: t('Dumbbells'),
  kettlebells: t('Kettlebells'),
  plates: t('Bar and plates'),
  stack: t('Machine stacks'),
  bands: t('Resistance bands'),
};

export const countedPairs = (count: number): string =>
  t('{count, plural, one{{count} pair} other{{count} pairs}}', { count });
export const countedKettlebells = (count: number): string =>
  t('{count, plural, one{{count} kettlebell} other{{count} kettlebells}}', { count });
const countedWeights = (count: number): string =>
  t('{count, plural, one{{count} weight} other{{count} weights}}', { count });
const countedBands = (count: number): string =>
  t('{count, plural, one{{count} band} other{{count} bands}}', { count });

const usualSet = (weights: string): string => t('Usual set · {weights}', { weights });

function listSummary(
  weights: GymWeights | null,
  kind: ListKind,
  usual: UsualWeights,
  unit: WeightUnit,
): string {
  const list = tickedWeights(weights, kind, usual);
  if (list.length === 0) return t('None');
  const [first, last] = [list[0]!, list.at(-1)!].map((kg) => plainWeight(kg, unit));
  const range = list.length === 1 ? `${first} ${unit}` : `${first}–${last} ${unit}`;
  const text = `${countedWeights(list.length)} · ${range}`;
  if (!weights?.[kind]) return usualSet(text);
  const bells = kind === 'kettlebells' ? kettlebellTotal(weights) : null;
  return bells === null || bells === list.length ? text : `${text} · ${countedKettlebells(bells)}`;
}

export function stackSummary({ min, max, step }: Stack, unit: WeightUnit): string {
  const range = `${plainWeight(min, unit)}–${shownWeight(max, unit)}`;
  return t('{range}, steps of {step}', { range, step: shownWeight(step, unit) });
}

function platesSummary(weights: GymWeights | null, unit: WeightUnit): string {
  const own = weights?.plates;
  if (!own) return t('As in Settings');
  const plates = (own.plates ?? []).map((kg) => plainWeight(kg, unit)).join(' · ');
  return [
    own.bar === undefined ? null : t('{weight} bar', { weight: shownWeight(own.bar, unit) }),
    plates,
  ]
    .filter(Boolean)
    .join(' · ');
}

function bandsSummary(weights: GymWeights | null): string {
  const bands = weights?.bands ?? [];
  if (bands.length === 0) return t('Not listed · any colour');
  const labels = shownBandLabels(bands);
  const count = bands.reduce((sum, band) => sum + (band.count ?? 1), 0);
  const ladder =
    labels.length === 1
      ? labels[0]
      : t('{lightest} to {heaviest}', { lightest: labels[0]!, heaviest: labels.at(-1)! });
  return `${countedBands(count)} · ${ladder}`;
}

/** What the gym has of a kind of weights, in one line. */
export function weightKindSummary(
  weights: GymWeights | null,
  kind: WeightKind,
  usual: UsualWeights & { stack: Stack },
  unit: WeightUnit,
): string {
  if (kind === 'plates') return platesSummary(weights, unit);
  if (kind === 'bands') return bandsSummary(weights);
  if (kind !== 'stack') return listSummary(weights, kind, usual, unit);
  const own = weights?.stack;
  return own ? stackSummary(own, unit) : usualSet(stackSummary(usual.stack, unit));
}

/** Every weight in a line, the middle left out of a long one: "2, 4, 6 … 36, 38, 40 kg". */
export function weightsPreview(weights: readonly number[], unit: WeightUnit): string {
  if (weights.length === 0) return '';
  const all = weights.map((kg) => plainWeight(kg, unit));
  const shown =
    all.length <= 10
      ? all.join(', ')
      : `${all.slice(0, 7).join(', ')} … ${all.slice(-3).join(', ')}`;
  return `${shown} ${unit}`;
}
