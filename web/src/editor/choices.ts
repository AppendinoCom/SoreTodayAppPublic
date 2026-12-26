import type { GymWeights } from '../api/types';
import { bandLabels, bandColourName, shownBandName, type GymBand } from '../gyms/weights/gymBands';
import type { Loose, SlotDocument } from './model';
import { t } from '../text/text';

/**
 * The list an exercise picks its load from, edited as the app does it (`choice_edit.dart`,
 * `choice_presets.dart`, `band_scale.dart`; fixtures/choice-edits.json, fixtures/choice-lists.json).
 */

/** A value of the list: its label, its colour and what it was called before. */
export type ChoiceValue = {
  label: string;
  color?: string;
  aka?: string[];
};

export type Direction = 'harder' | 'easier';
/** What a band does in the exercise: helps, or is the load. */
export type BandRole = 'assistance' | 'resistance';

export type ChoiceList = {
  values: ChoiceValue[];
  /** Whether a value further down is harder or easier. */
  laterIs: Direction;
  /** The bands of the gym trained at take the place of the values. */
  source?: 'gymBands';
  band?: BandRole;
  /** The value the plan aims at. */
  target?: string;
  /** What a saved list is called. */
  name?: string;
};

const isValue = (value: unknown): value is ChoiceValue =>
  typeof value === 'object' && value !== null && typeof (value as ChoiceValue).label === 'string';

/** A stored list; what is no value of one is left out. */
export function listOf(stored: Loose | undefined): ChoiceList {
  const { values, laterIs, ...rest } = stored ?? {};
  return {
    ...rest,
    laterIs: laterIs === 'easier' ? 'easier' : 'harder',
    values: Array.isArray(values) ? values.filter(isValue) : [],
  };
}

/** The exercise picking its load from `list`: its own copy, without the name of a saved one. */
export function withList(slot: SlotDocument, list: ChoiceList): SlotDocument {
  const choices: Loose = { ...list };
  delete choices['name'];
  return { ...slot, input: 'choice', choices };
}

const withValue = (list: ChoiceList, index: number, value: ChoiceValue): ChoiceList => ({
  ...list,
  values: list.values.map((before, at) => (at === index ? value : before)),
});

export function addChoice(list: ChoiceList, label: string): ChoiceList {
  const name = label.trim();
  return name === '' ? list : { ...list, values: [...list.values, { label: name }] };
}

/**
 * The value under another label: it keeps its colour and remembers what it was called, so sets
 * logged under the old name still find it.
 */
export function renameChoice(list: ChoiceList, index: number, label: string): ChoiceList {
  const value = list.values[index];
  const name = label.trim();
  if (!value || name === '' || name === value.label) return list;
  const { aka: before = [], ...rest } = value;
  const aka = [...new Set([...before, value.label])].filter(
    (old) => old.toLowerCase() !== name.toLowerCase(),
  );
  return withValue(list, index, { ...rest, label: name, ...(aka.length > 0 && { aka }) });
}

export function recolorChoice(list: ChoiceList, index: number, color: string | null): ChoiceList {
  const value = list.values[index];
  if (!value) return list;
  const next: ChoiceValue = { ...value };
  if (color === null) delete next.color;
  else next.color = color;
  return withValue(list, index, next);
}

export function moveChoice(list: ChoiceList, from: number, to: number): ChoiceList {
  const values = [...list.values];
  const [value] = values.splice(from, 1);
  if (!value) return list;
  values.splice(Math.min(Math.max(to, 0), values.length), 0, value);
  return { ...list, values };
}

export const removeChoice = (list: ChoiceList, index: number): ChoiceList => ({
  ...list,
  values: list.values.filter((_, at) => at !== index),
});

/**
 * The value of an assistance ladder for a set without a band: the hardest one. The plan and the log
 * keep it in English, as the app does (`noBandLabel`); `choiceText` is what the lifter reads.
 */
export const NO_BAND = 'No band';

export const choiceText = (label: string): string =>
  label === NO_BAND ? t('No band') : shownBandName(label);

/** The colours most sets of bands run in, lightest first: where a gym lists no bands. */
const GENERIC_BANDS: readonly GymBand[] = [
  '#F9D648',
  '#D94141',
  '#3E9B4F',
  '#3C6FD1',
  '#2B2B2B',
  '#7B4FC4',
].map((color) => ({ color }));

export type BuiltInList = 'assistanceBands' | 'resistanceBands';

/** A list of band colours every plan can start from, lightest first. */
export const builtInList = (kind: BuiltInList): ChoiceList => ({
  laterIs: kind === 'resistanceBands' ? 'harder' : 'easier',
  values: GENERIC_BANDS.map(({ color }) => ({ label: bandColourName(color), color })),
});

/** What a band answers to beside its label: its colour, and values of that colour it stood for. */
function formerLabels(band: GymBand, label: string, legacy: readonly ChoiceValue[]): string[] {
  const color = band.color.toUpperCase();
  const same = legacy.filter((value) => value.color?.toUpperCase() === color);
  const names = [
    bandColourName(color),
    ...same.flatMap((value) => [value.label, ...(value.aka ?? [])]),
  ];
  return [...new Set(names)].filter((name) => name.toLowerCase() !== label.toLowerCase());
}

/** The ladder of `bands` for what a band does; helping, the hardest value is no band at all. */
function bandList(
  band: BandRole,
  bands: readonly GymBand[],
  legacy: readonly ChoiceValue[],
): ChoiceList {
  const listed = bands.length === 0 ? GENERIC_BANDS : bands;
  const labels = bandLabels(listed);
  const values = listed.map((each, index): ChoiceValue => {
    const label = labels[index]!;
    const aka = formerLabels(each, label, legacy);
    return { label, color: each.color.toUpperCase(), ...(aka.length > 0 && { aka }) };
  });
  return {
    ...{ source: 'gymBands', band },
    laterIs: band === 'assistance' ? 'easier' : 'harder',
    values: band === 'assistance' ? [{ label: NO_BAND }, ...values] : values,
  };
}

/** A list that stands for the gym's bands, as a plan keeps it: with plain colours for its values. */
export const gymBandList = (band: BandRole): ChoiceList => bandList(band, [], []);

export const isGymBands = (list: ChoiceList): boolean => list.source === 'gymBands';

/** The list as it is picked from at a gym: with its bands, when it stands for them. */
export function listAtGym(list: ChoiceList, weights: GymWeights | null | undefined): ChoiceList {
  if (!isGymBands(list)) return list;
  const atGym = bandList(list.band ?? 'resistance', weights?.bands ?? [], list.values);
  return list.target === undefined ? atGym : { ...atGym, target: list.target };
}

/** The gym's bands doing something else, still aimed at the same band. */
export function withBandRole(list: ChoiceList, band: BandRole): ChoiceList {
  const { target, values } = list;
  return { ...gymBandList(band), values, ...(target !== undefined && { target }) };
}

export function withTarget(list: ChoiceList, target: string | null): ChoiceList {
  const next: ChoiceList = { ...list };
  if (target === null) delete next.target;
  else next.target = target;
  return next;
}

/** The bands of the gym turned into a list of the plan's own. */
export const ownList = (atGym: ChoiceList): ChoiceList => ({
  laterIs: atGym.laterIs,
  values: atGym.values.filter(({ label }) => label !== NO_BAND),
});

/** The value a label names, by its name now or one it had before. */
export function valueNamed(list: ChoiceList, label: string | undefined): ChoiceValue | undefined {
  const wanted = label?.trim().toLowerCase();
  return list.values.find((value) =>
    [value.label, ...(value.aka ?? [])].some((name) => name.trim().toLowerCase() === wanted),
  );
}

/** The setting the lifter's saved lists are kept under. */
export const SAVED_LISTS = 'choiceScales';

export type SavedList = ChoiceList & { name: string };

const isNamed = (list: ChoiceList): list is SavedList => (list.name ?? '').trim() !== '';

/** The lifter's saved lists; anything that is not a named list is left out. */
export const savedLists = (stored: unknown): SavedList[] =>
  Array.isArray(stored)
    ? stored
        .filter((entry): entry is Loose => typeof entry === 'object' && entry !== null)
        .map(listOf)
        .filter(isNamed)
    : [];

/** With `list` kept under `name`, in place of one already called so. */
export function withSavedList(
  saved: readonly SavedList[],
  list: ChoiceList,
  name: string,
): SavedList[] {
  const called = name.trim();
  if (called === '') return [...saved];
  const named: SavedList = {
    name: called,
    laterIs: list.laterIs,
    values: list.values.map(({ label, color }) => ({ label, ...(color && { color }) })),
  };
  const at = saved.findIndex((each) => each.name.toLowerCase() === called.toLowerCase());
  return at < 0 ? [...saved, named] : saved.map((each, index) => (index === at ? named : each));
}

export const withoutSavedList = (saved: readonly SavedList[], name: string): SavedList[] =>
  saved.filter((each) => each.name !== name);
