import type { GymWeights } from '../../api/types';
import { displayedWeight, fromDisplayedWeight, type WeightUnit } from '../../prefs/appPrefs';
import { detectSeries, lightestFirst, toGram, weightsOf, type WeightSeries } from './weightSeries';
import { locale } from '../../text/text';

/**
 * Which dumbbells and kettlebells a gym has, changed as the app changes them
 * (`gym_weights_logic.dart`; fixtures/gym-weight-edits.json). Kilograms; a list the gym does not
 * say is the usual set, and its first change starts from that set.
 */

export type ListKind = 'dumbbells' | 'kettlebells';
export type UsualWeights = Record<ListKind, readonly number[]>;

const range = (from: number, to: number, step: number): number[] =>
  Array.from({ length: Math.round((to - from) / step) + 1 }, (_, index) => from + index * step);
const pounds = (values: readonly number[]): number[] =>
  values.map((value) => toGram(fromDisplayedWeight(value, 'lb')));

const KETTLEBELLS = [...range(2, 28, 2), ...range(32, 48, 4)];
const CHOICES: Record<ListKind, Record<WeightUnit, readonly number[]>> = {
  dumbbells: {
    kg: [...range(1, 10, 1), ...range(12.5, 80, 2.5)],
    lb: pounds([...range(2.5, 10, 2.5), ...range(15, 150, 5)]),
  },
  // Kettlebells are cast in kilograms, whatever the lifter counts in.
  kettlebells: { kg: KETTLEBELLS, lb: KETTLEBELLS },
};

/** The weights offered to tick. */
export const weightChoices = (kind: ListKind, unit: WeightUnit): readonly number[] =>
  CHOICES[kind][unit];

/** The steps a range can go up in, in kilograms. */
export const stepChoices = (unit: WeightUnit): number[] =>
  unit === 'kg'
    ? [0.5, 1, 1.25, 2, 2.5, 4, 5]
    : [1, 2.5, 5, 10].map((value) => fromDisplayedWeight(value, 'lb'));

/** Each weight once, to the gram, lightest first. */
const tidy = (weights: readonly number[]): number[] =>
  lightestFirst([...new Set(weights.map(toGram))]);

/** The weights with a part changed; null takes it away, and nothing said at all is null. */
export function withPart<K extends keyof GymWeights>(
  weights: GymWeights | null,
  part: K,
  value: GymWeights[K] | null,
): GymWeights | null {
  const rest = Object.entries(weights ?? {}).filter(([key]) => key !== part);
  const next = Object.fromEntries(
    value === null || value === undefined ? rest : [...rest, [part, value]],
  );
  return Object.keys(next).length === 0 ? null : (next as GymWeights);
}

export const holdsWeight = (list: readonly number[], kilograms: number): boolean =>
  list.some((weight) => Math.abs(weight - kilograms) < 0.001);

/** The weights of a kind the gym has: its own list, else the usual set. */
export const tickedWeights = (
  weights: GymWeights | null,
  kind: ListKind,
  usual: UsualWeights,
): number[] => tidy(weights?.[kind] ?? usual[kind]);

/** Counts above one, by weight: one is what a weight on the list means anyway. */
const tidyCounts = (counts: readonly { kg: number; count: number }[]) =>
  counts
    .filter(({ count }) => count > 1)
    .map((entry) => ({ ...entry, kg: toGram(entry.kg) }))
    .sort((a, b) => a.kg - b.kg);

/**
 * The gym with a list of its own. Kettlebells say how many of each from then on, one unless set,
 * and a weight that leaves the list takes its count along.
 */
export function withList(
  weights: GymWeights | null,
  kind: ListKind,
  list: readonly number[],
): GymWeights | null {
  const listed = withPart(weights, kind, tidy(list));
  if (kind === 'dumbbells') return listed;
  const counts = (weights?.kettlebellCounts ?? []).filter(({ kg }) => holdsWeight(list, kg));
  return withPart(listed, 'kettlebellCounts', tidyCounts(counts));
}

/** Back to the usual set. */
export function withUsualList(weights: GymWeights | null, kind: ListKind): GymWeights | null {
  const rest = withPart(weights, kind, null);
  return kind === 'dumbbells' ? rest : withPart(rest, 'kettlebellCounts', null);
}

export function toggledWeight(
  weights: GymWeights | null,
  kind: ListKind,
  usual: UsualWeights,
  kilograms: number,
): GymWeights | null {
  const list = tickedWeights(weights, kind, usual);
  return withList(
    weights,
    kind,
    holdsWeight(list, kilograms)
      ? list.filter((weight) => !holdsWeight([weight], kilograms))
      : [...list, kilograms],
  );
}

/** With a weight typed in; nothing changes for one already there or one that makes no sense. */
export function withTypedWeight(
  weights: GymWeights | null,
  kind: ListKind,
  usual: UsualWeights,
  kilograms: number | null,
): GymWeights | null {
  if (kilograms === null || !Number.isFinite(kilograms) || kilograms <= 0 || kilograms > 500)
    return weights;
  const list = tickedWeights(weights, kind, usual);
  return holdsWeight(list, kilograms)
    ? weights
    : withList(weights, kind, [...list, toGram(kilograms)]);
}

/** The most kettlebells of one weight a lifter can say a gym has. */
export const MAX_KETTLEBELLS = 10;

export const kettlebellCount = (weights: GymWeights | null, kilograms: number): number =>
  weights?.kettlebellCounts?.find(({ kg }) => toGram(kg) === toGram(kilograms))?.count ?? 1;

/** With this many kettlebells of a weight, which is on the list from then on. */
export function withKettlebellCount(
  weights: GymWeights | null,
  usual: UsualWeights,
  kilograms: number,
  count: number,
): GymWeights | null {
  const list = tickedWeights(weights, 'kettlebells', usual);
  const listed = withList(
    weights,
    'kettlebells',
    holdsWeight(list, kilograms) ? list : [...list, kilograms],
  );
  const others = (listed?.kettlebellCounts ?? []).filter(
    ({ kg }) => toGram(kg) !== toGram(kilograms),
  );
  const said = Math.min(Math.max(count, 1), MAX_KETTLEBELLS);
  return withPart(
    listed,
    'kettlebellCounts',
    tidyCounts([...others, { kg: kilograms, count: said }]),
  );
}

/** How many kettlebells there are in all; null when the gym does not say how many of each. */
export function kettlebellTotal(weights: GymWeights | null): number | null {
  if (!weights?.kettlebells || !weights.kettlebellCounts) return null;
  return tidy(weights.kettlebells).reduce((sum, kg) => sum + kettlebellCount(weights, kg), 0);
}

export type ListMode = 'range' | 'each';

/**
 * How a list opens: as a range when it is mostly one even series, else to pick each. Kettlebells
 * are counted one by one, so they are always picked.
 */
export function openingMode(kind: ListKind, ticked: readonly number[]): ListMode {
  if (kind === 'kettlebells') return 'each';
  const series = detectSeries(ticked);
  return series !== null && series.extras.length <= 6 ? 'range' : 'each';
}

/**
 * A list as a series that writes the very same list back; without an even series in it, the
 * lightest alone is the range and the rest are extras.
 */
export function seriesOf(
  ticked: readonly number[],
  choices: readonly number[],
  unit: WeightUnit,
): WeightSeries {
  const found = detectSeries(ticked, choices);
  if (found !== null) return found;
  const [first = choices[0]!, ...rest] = lightestFirst(ticked);
  const anchors = [first, ...rest, ...choices];
  return { lightest: first, heaviest: first, step: stepChoices(unit)[2]!, extras: rest, anchors };
}

/** The usual choices and any odd weight the gym already has. */
export const pickedFrom = (choices: readonly number[], ticked: readonly number[]): number[] =>
  lightestFirst([...choices, ...ticked.filter((kg) => !holdsWeight(choices, kg))]);

export const sameWeights = (a: readonly number[], b: readonly number[]): boolean =>
  a.length === b.length && a.every((kg, index) => Math.abs(kg - b[index]!) < 0.0005);

/** The series being edited while it still writes out the stored list, else read anew from it. */
export const keptSeries = (
  kept: WeightSeries | null,
  ticked: readonly number[],
  choices: readonly number[],
  unit: WeightUnit,
): WeightSeries =>
  kept !== null && sameWeights(weightsOf(kept), ticked) ? kept : seriesOf(ticked, choices, unit);

/** What was typed as a weight, in kilograms; null when it is no number above zero. */
export function typedKilograms(text: string, unit: WeightUnit): number | null {
  const value = Number(text.trim().replace(',', '.'));
  return text.trim() === '' || !Number.isFinite(value) || value <= 0
    ? null
    : fromDisplayedWeight(value, unit);
}

/** "12.5 kg" in the lifter's unit; pounds are shown whole or to a tenth. */
export const shownWeight = (kilograms: number, unit: WeightUnit): string =>
  `${plainWeight(kilograms, unit)} ${unit}`;

export const plainWeight = (kilograms: number, unit: WeightUnit): string =>
  new Intl.NumberFormat(locale(), { maximumFractionDigits: 2 }).format(
    displayedWeight(kilograms, unit),
  );
