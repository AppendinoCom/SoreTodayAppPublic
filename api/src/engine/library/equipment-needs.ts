import { ruledItems } from './equipment-rules.js';
import { COARSE_ITEMS } from './gym-items.js';

/** What an exercise needs of a gym (the app's `equipment_needs.dart`, `name_rules.dart`). */

/** One thing an exercise needs: any one of `anyOf` will do. */
export interface EquipmentNeed {
  anyOf: readonly string[];
  /** What the need is called when it is missing. */
  label: string;
}

interface Named {
  name: string;
  equipment: readonly string[];
}

const LOADED = [
  ...['barbell', 'dumbbell', 'kettlebell', 'ez-bar', 'smith-machine'],
  ...['cable', 'added-weight', 'band', 'medicine-ball'],
];
/** Free weights a lifter sits on a bench for. */
const SEATED_WITH = ['barbell', 'dumbbell', 'kettlebell', 'ez-bar'];
const FLAT_BENCH = ['flat-bench', 'adjustable-bench', 'bench-press-station'];

/** Lower case, hyphens and other punctuation as spaces. */
export const normalizedName = (name: string): string =>
  name
    .toLowerCase()
    .replace(/[^a-z0-9°']+/g, ' ')
    .replaceAll("'", '')
    .trim();

const need = (anyOf: readonly string[], label: string): EquipmentNeed => ({ anyOf, label });

function benchNeed(name: string, listed: readonly string[]): EquipmentNeed | null {
  if (/ball|bosu|machine|on box|floor|kneeling/.test(name) || listed.includes('machine'))
    return null;
  if (listed.includes('bench') || listed.some((id) => LOADED.includes(id))) {
    if (/preacher/.test(name)) return need(['preacher-bench'], 'bench');
    if (/incline/.test(name)) return need(['incline-bench', 'adjustable-bench'], 'bench');
    if (/decline/.test(name)) return need(['decline-bench', 'adjustable-bench'], 'bench');
  }
  const isSeated =
    listed.some((id) => SEATED_WITH.includes(id)) && /\bseated\b/.test(name) && !/calf/.test(name);
  return isSeated || /\bbench\b|hip thrust/.test(name) ? need(FLAT_BENCH, 'bench') : null;
}

function rackNeed(name: string, listed: readonly string[]): EquipmentNeed | null {
  if (!listed.includes('barbell')) return null;
  if (/landmine/.test(name)) return need(['landmine'], 'landmine');
  if (/t bar/.test(name)) return need(['landmine', 't-bar-row'], 'landmine');
  if (/bench press/.test(name) && !/floor/.test(name))
    return need(['squat-rack', 'power-rack', 'bench-press-station'], 'bench-press-station');
  if (/squat/.test(name) && !/jump|hack|zercher|split/.test(name))
    return need(['squat-rack', 'power-rack'], 'squat-rack');
  return null;
}

/** A bar to hang from, for pull-ups and chin-ups that list no bar. */
function hangNeed(name: string, listed: readonly string[]): EquipmentNeed | null {
  if (['pull-up-bar', 'machine', 'dip-station'].some((id) => listed.includes(id))) return null;
  if (!['bodyweight', 'band', 'added-weight'].some((id) => listed.includes(id))) return null;
  if (/ring|bench|inverted|towel|suspend|row/.test(name)) return null;
  return /pull ?ups?\b|chin ?ups?\b|\bchin\b|muscle ?up|dead hang/.test(name)
    ? need(['pull-up-bar'], 'pull-up-bar')
    : null;
}

interface PlaceRule {
  words: RegExp;
  /** Not when the exercise lists it already, or its name says otherwise. */
  unless?: string;
  not?: RegExp;
  need: EquipmentNeed;
}

/** What bodyweight exercises are done on: parallel bars, rings, straps, a ball, a treadmill. */
const PLACES: readonly PlaceRule[] = [
  {
    words: /parallel bars|captains chair/,
    unless: 'dip-station',
    need: need(['dip-station', 'captains-chair'], 'dip-station'),
  },
  { words: /\brings?\b/, need: need(['gymnastic-rings'], 'gymnastic-rings') },
  {
    words: /suspen|straps|\btrx\b/,
    not: /strap\b/,
    need: need(['suspension-trainer', 'gymnastic-rings'], 'suspension-trainer'),
  },
  { words: /box jump/, need: need(['plyo-box'], 'plyo-box') },
  {
    words: /\bbox\b|step ?ups?\b/,
    not: /box jump/,
    need: need(['plyo-box', 'step-platform', 'flat-bench', 'adjustable-bench'], 'plyo-box'),
  },
  {
    words: /exercise ball|stability ball|swiss ball/,
    unless: 'stability-ball',
    need: need(['stability-ball'], 'stability-ball'),
  },
  {
    words: /treadmill|run equipment/,
    unless: 'cardio-machine',
    need: need(['treadmill'], 'treadmill'),
  },
  { words: /tire/, need: need(['tire'], 'tire') },
  { words: /sledge/, need: need(['sledgehammer'], 'sledgehammer') },
];

const placeNeeds = (name: string, listed: readonly string[]): EquipmentNeed[] =>
  PLACES.filter(
    ({ words, unless, not }) =>
      words.test(name) &&
      !(unless !== undefined && listed.includes(unless)) &&
      !(not?.test(name) ?? false),
  ).map((rule) => rule.need);

function listedNeed(id: string, name: string): EquipmentNeed | null {
  if (id === 'bodyweight' || id === 'other') return null;
  const ruled = ruledItems(id, name);
  if (ruled !== undefined) return need(ruled, ruled[0]!);
  // An item an exercise lists itself, or an id nobody knows: then nothing can meet it.
  return need(COARSE_ITEMS[id] ?? [id], id);
}

const holds = (need: EquipmentNeed, other: EquipmentNeed): boolean =>
  other.anyOf.every((id) => need.anyOf.includes(id));

/** Without repeats, and without a need another one narrows. */
function tidy(needs: readonly EquipmentNeed[]): EquipmentNeed[] {
  const kept: EquipmentNeed[] = [];
  for (const each of needs) {
    const isNarrowed = needs.some((o) => o.anyOf.length < each.anyOf.length && holds(each, o));
    const isKept = kept.some((k) => k.anyOf.length === each.anyOf.length && holds(k, each));
    if (!isNarrowed && !isKept) kept.push(each);
  }
  return kept;
}

/** Everything an exercise needs; nothing for a body alone or one that does not say. */
export function needsOf({ name: raw, equipment }: Named): EquipmentNeed[] {
  const name = normalizedName(raw);
  const needs = [
    ...equipment.map((id) => listedNeed(id, name)),
    ...[benchNeed(name, equipment), rackNeed(name, equipment), hangNeed(name, equipment)],
    ...placeNeeds(name, equipment),
  ];
  return tidy(needs.filter((each) => each !== null));
}

/** What an exercise needs that a gym with these items lacks. */
export const missingEquipment = (exercise: Named, items: ReadonlySet<string>): string[] =>
  needsOf(exercise)
    .filter(({ anyOf }) => !anyOf.some((id) => items.has(id)))
    .map(({ label }) => label);

/** Whether an exercise can be done with these items; without a gym everything is possible. */
export function gymFitOf(
  exercise: Named,
  items: ReadonlySet<string> | null,
): 'possible' | 'unknown' | 'missing' {
  if (items === null) return 'possible';
  if (exercise.equipment.length === 0) return 'unknown';
  return missingEquipment(exercise, items).length === 0 ? 'possible' : 'missing';
}
