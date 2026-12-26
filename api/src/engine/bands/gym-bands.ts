import { isRecord, type JsonRecord } from '../plan/program-day.js';
import { bandRoleOf, type BandRole, type BandedExercise } from './band-role.js';
import { placeOf, scaleFrom, type ChoiceScale, type ChoiceValue } from './choice-scale.js';

/**
 * The bands a set is picked from at the gym trained at (the app's `withGymBands`): a list that
 * stands for the gym's bands takes that gym's, and so does an exercise whose load is a band.
 */

/** The value of an assistance ladder for a set done without a band. */
export const NO_BAND = 'No band';

const PALETTE = new Map([
  ['#F9D648', 'Yellow'],
  ['#F08A2C', 'Orange'],
  ['#D94141', 'Red'],
  ['#E06AA6', 'Pink'],
  ['#7B4FC4', 'Purple'],
  ['#3C6FD1', 'Blue'],
  ['#3E9B4F', 'Green'],
  ['#8B5A2B', 'Brown'],
  ['#2B2B2B', 'Black'],
  ['#9E9E9E', 'Grey'],
]);

/** The ladder of a gym that lists no bands, lightest first. */
const GENERIC = ['#F9D648', '#D94141', '#3E9B4F', '#3C6FD1', '#2B2B2B', '#7B4FC4'];

interface Band {
  color: string;
  name: string | null;
  /** The middle of what it pulls, kilograms; null when the gym does not say. */
  midKg: number | null;
}

const textOf = (value: unknown): string | null =>
  typeof value === 'string' && value.trim() !== '' ? value.trim() : null;

const kilogramsOf = (value: unknown): number | null =>
  typeof value === 'number' && Number.isFinite(value) && value > 0
    ? Math.round(value * 1000) / 1000
    : null;

/** Bands are sold by a range of pull; one value is a range from it to itself. */
function midOf(band: JsonRecord): number | null {
  const [min, max] = [kilogramsOf(band['minKg']), kilogramsOf(band['maxKg'])];
  const [low, high] = [min ?? max, max ?? min];
  return low === null || high === null ? null : (low + high) / 2;
}

/** The bands of a gym's `weights`, lightest first; what is not a band is left out. */
function bandsOf(weights: unknown): Band[] {
  const bands = isRecord(weights) && Array.isArray(weights['bands']) ? weights['bands'] : [];
  return bands.filter(isRecord).flatMap((band) => {
    const { color, name } = band;
    if (typeof color !== 'string' || !/^#[0-9a-fA-F]{6}$/.test(color)) return [];
    return [{ color: color.toUpperCase(), name: textOf(name), midKg: midOf(band) }];
  });
}

const colourName = (color: string) => PALETTE.get(color) ?? 'Band';

/** Each band's own name, else its colour's; one that would read the same again is numbered. */
function labelsOf(bands: readonly Band[]): string[] {
  const seen = new Map<string, number>();
  return bands.map((band) => {
    const label = band.name ?? colourName(band.color);
    const count = (seen.get(label.toLowerCase()) ?? 0) + 1;
    seen.set(label.toLowerCase(), count);
    return count === 1 ? label : `${label} ${count}`;
  });
}

/** The rungs of a gym's bands. `stored` are the plan's own values: their names still find a band. */
function rungsOf(bands: readonly Band[], stored: readonly ChoiceValue[]): ChoiceValue[] {
  const labels = labelsOf(bands);
  return bands.map(({ color }, at) => {
    const label = labels[at] ?? colourName(color);
    const former = stored
      .filter((value) => value.color?.toUpperCase() === color)
      .flatMap((value) => [value.label, ...value.aka]);
    const aka = [...new Set([colourName(color), ...former])].filter(
      (name) => name.toLowerCase() !== label.toLowerCase(),
    );
    return { label, color, aka };
  });
}

/** The ladder of a gym's bands for a band in `role`, lightest first. */
export function bandLadder(
  role: BandRole,
  weights: unknown,
  stored: readonly ChoiceValue[],
): ChoiceScale {
  const listed = bandsOf(weights);
  const bands =
    listed.length > 0 ? listed : GENERIC.map((color) => ({ color, name: null, midKg: null }));
  const rungs = rungsOf(bands, stored);
  const assists = role === 'assistance';
  return {
    values: assists ? [{ label: NO_BAND, color: null, aka: [] }, ...rungs] : rungs,
    laterIs: assists ? 'easier' : 'harder',
    band: role,
  };
}

/** What the band `label` names in a gym with `weights` pulls, kilograms; null when not known. */
export function bandPull(label: string, weights: unknown): number | null {
  const bands = bandsOf(weights);
  const at = placeOf(rungsOf(bands, []), label);
  return at === null ? null : (bands[at]?.midKg ?? null);
}

const ROLES: readonly unknown[] = ['assistance', 'resistance', 'addedToWeight'];
const isRole = (value: unknown): value is BandRole => ROLES.includes(value);

/**
 * The list a set of `slot` picks its load from at a gym with `weights`: null for a slot whose load
 * is typed. A slot logged by weight that says nothing else follows what its exercise does with a
 * band.
 */
export function slotScale(
  slot: JsonRecord,
  exercise: BandedExercise | undefined,
  weights: unknown,
): ChoiceScale | null {
  const { choices } = slot;
  const input = slot['input'] ?? 'numeric';
  if (input === 'choice') {
    const stored = scaleFrom(choices);
    if (!isRecord(choices) || choices['source'] !== 'gymBands') return stored;
    return isRole(choices['band']) ? bandLadder(choices['band'], weights, stored.values) : stored;
  }
  if (input !== 'numeric' || isRecord(choices) || exercise === undefined) return null;
  const role = bandRoleOf(exercise);
  return role === null || role === 'addedToWeight' ? null : bandLadder(role, weights, []);
}
