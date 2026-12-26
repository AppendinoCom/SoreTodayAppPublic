import type { GymWeights } from '../../api/types';
import { displayedWeight, fromDisplayedWeight, type WeightUnit } from '../../prefs/appPrefs';
import { plainWeight, withPart } from './weightLists';
import { toGram } from './weightSeries';
import { t } from '../../text/text';

/**
 * The bands of a gym, lightest first: the order is the ladder a set picks from (the app's
 * `gym_bands.dart` and `gym_band_edit.dart`; fixtures/gym-weight-edits.json).
 */
export type GymBand = NonNullable<GymWeights['bands']>[number];

/** The colours a band can be, by the words people use. English: plans and gyms store them. */
export const BAND_PALETTE = [
  { name: 'Yellow', hex: '#F9D648' },
  { name: 'Orange', hex: '#F08A2C' },
  { name: 'Red', hex: '#D94141' },
  { name: 'Pink', hex: '#E06AA6' },
  { name: 'Purple', hex: '#7B4FC4' },
  { name: 'Blue', hex: '#3C6FD1' },
  { name: 'Green', hex: '#3E9B4F' },
  { name: 'Brown', hex: '#8B5A2B' },
  { name: 'Black', hex: '#2B2B2B' },
  { name: 'Grey', hex: '#9E9E9E' },
] as const;

/** Most bands of one kind a gym can say it has. */
export const MAX_BAND_COUNT = 20;
/** Most bands the server keeps for a gym. */
export const MAX_BANDS = 40;

/** A colour in words; one of no name is just a band. */
export const bandColourName = (hex: string): string =>
  BAND_PALETTE.find((colour) => colour.hex === hex.toUpperCase())?.name ?? 'Band';

/** What each band is called where it is picked: its name, else its colour, numbered on repeat. */
export function bandLabels(bands: readonly GymBand[]): string[] {
  const seen = new Map<string, number>();
  return bands.map((band) => {
    const label = band.name?.trim() || bandColourName(band.color);
    const nth = (seen.get(label.toLowerCase()) ?? 0) + 1;
    seen.set(label.toLowerCase(), nth);
    return nth === 1 ? label : `${label} ${nth}`;
  });
}

const SHOWN_NAMES: Readonly<Record<string, string>> = {
  Yellow: t('Yellow'),
  Orange: t('Orange'),
  Red: t('Red'),
  Pink: t('Pink'),
  Purple: t('Purple'),
  Blue: t('Blue'),
  Green: t('Green'),
  Brown: t('Brown'),
  Black: t('Black'),
  Grey: t('Grey'),
  Band: t('Band'),
};

/** A stored band name as it is shown, "Yellow 2" too; a name of the lifter's own stays. */
export function shownBandName(name: string): string {
  const [, word = name, nth = ''] = /^(.*?)( \d+)?$/.exec(name) ?? [];
  return Object.hasOwn(SHOWN_NAMES, word) ? `${SHOWN_NAMES[word]}${nth}` : name;
}

/** `bandLabels` as they are shown: only what a band is called by its colour is translated. */
export const shownBandLabels = (bands: readonly GymBand[]): string[] =>
  bandLabels(bands).map((label, index) =>
    bands[index]?.name?.trim() ? label : shownBandName(label),
  );

const power = (hex: string, minKg: number, maxKg: number): GymBand => ({
  color: hex,
  minKg,
  maxKg,
});

/** Common sets to start the list from: long bands with their pull, small ones by colour only. */
export const BAND_STARTERS: readonly { name: string; bands: readonly GymBand[] }[] = [
  {
    name: t('Power bands'),
    bands: [
      power('#F9D648', 2, 7),
      power('#D94141', 7, 16),
      power('#2B2B2B', 11, 27),
      power('#7B4FC4', 16, 36),
      power('#3E9B4F', 23, 54),
      power('#3C6FD1', 30, 68),
    ],
  },
  {
    name: t('Mini bands'),
    bands: ['#F9D648', '#D94141', '#3E9B4F', '#3C6FD1', '#2B2B2B'].map((color) => ({ color })),
  },
];

/** The gym with these bands; none listed is the gym not saying. */
export const withBands = (
  weights: GymWeights | null,
  bands: readonly GymBand[],
): GymWeights | null => withPart(weights, 'bands', bands.length === 0 ? null : [...bands]);

/** With a new band at the end, in the first colour no band has yet. */
export function addedBand(bands: readonly GymBand[]): GymBand[] {
  const used = new Set(bands.map(({ color }) => color.toUpperCase()));
  const free = BAND_PALETTE.find(({ hex }) => !used.has(hex)) ?? BAND_PALETTE[0];
  return [...bands, { color: free.hex }];
}

export const replacedBand = (bands: readonly GymBand[], index: number, band: GymBand): GymBand[] =>
  bands.map((each, at) => (at === index ? band : each));

export const removedBand = (bands: readonly GymBand[], index: number): GymBand[] =>
  bands.filter((_, at) => at !== index);

/** With the band at `from` moved to the place `to`. */
export function movedBand(bands: readonly GymBand[], from: number, to: number): GymBand[] {
  const moved = [...bands];
  const [band] = moved.splice(from, 1);
  if (band) moved.splice(Math.min(Math.max(to, 0), moved.length), 0, band);
  return moved;
}

const middleOf = ({ minKg, maxKg }: GymBand): number | null => {
  const from = minKg ?? maxKg;
  const to = maxKg ?? minKg;
  return from === undefined || to === undefined ? null : (from + to) / 2;
};

/** Lightest first; a band of unknown strength keeps its place among those, after the known ones. */
export function sortedByStrength(bands: readonly GymBand[]): GymBand[] {
  const known = bands.filter((band) => middleOf(band) !== null);
  return [
    ...known.sort((a, b) => middleOf(a)! - middleOf(b)!),
    ...bands.filter((band) => middleOf(band) === null),
  ];
}

/** What the form of one band holds, as typed. */
export interface BandForm {
  color: string;
  name: string;
  from: string;
  to: string;
  count: number;
}

export function bandForm(band: GymBand, unit: WeightUnit): BandForm {
  const shown = (kilograms: number | undefined) =>
    kilograms === undefined ? '' : String(Math.round(displayedWeight(kilograms, unit) * 10) / 10);
  return {
    color: band.color.toUpperCase(),
    name: band.name ?? '',
    from: shown(band.minKg ?? band.maxKg),
    to: band.maxKg === band.minKg ? '' : shown(band.maxKg),
    count: band.count ?? 1,
  };
}

const typed = (text: string, unit: WeightUnit): number | undefined => {
  const value = Number(text.trim().replace(',', '.'));
  return text.trim() === '' || !Number.isFinite(value) || value <= 0
    ? undefined
    : toGram(fromDisplayedWeight(value, unit));
};

/** The band as the form says it: one value is a range from it to itself, a range runs upwards. */
export function bandOf(form: BandForm, unit: WeightUnit, before: GymBand): GymBand {
  const [from, to] = [typed(form.from, unit), typed(form.to, unit)];
  const known = [from, to].filter((value) => value !== undefined);
  const said = ['name', 'minKg', 'maxKg', 'count'];
  const rest = Object.fromEntries(Object.entries(before).filter(([key]) => !said.includes(key)));
  const count = Math.min(Math.max(form.count, 1), MAX_BAND_COUNT);
  return {
    ...rest,
    color: form.color,
    ...(form.name.trim() !== '' && { name: form.name.trim() }),
    ...(known.length > 0 && { minKg: Math.min(...known), maxKg: Math.max(...known) }),
    ...(count !== 1 && { count }),
  };
}

/** "7–16 kg", "10 kg" for one value; null when not known. */
export function bandStrength({ minKg, maxKg }: GymBand, unit: WeightUnit): string | null {
  const from = minKg ?? maxKg;
  const to = maxKg ?? minKg;
  if (from === undefined || to === undefined) return null;
  const [low, high] = [plainWeight(from, unit), plainWeight(to, unit)];
  return low === high ? `${low} ${unit}` : `${low}–${high} ${unit}`;
}
