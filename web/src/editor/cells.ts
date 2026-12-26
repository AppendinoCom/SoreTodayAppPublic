import type { EffortScale } from '../prefs/appPrefs';
import { showEffort, storeEffort } from '../prefs/effort';
import { formatClock, formatMeters } from '../lib/format';
import type { PlannedSet, SlotDocument } from './model';
import { percentLabel, readPercent, shareText } from './percent';
import type { SlotChange } from './slotPatches';
import {
  cardioText,
  setTypeOf,
  setWarmupCount,
  slotSets,
  withPercent,
  withReps,
  withRest,
  withRir,
  withSets,
} from './sets';
import { countOfSets } from '../text/counts';
import { planText } from '../text/planTexts';
import { t } from '../text/text';

/**
 * The cells of the day table: what an exercise prescribes in a few characters, and what a lifter
 * means by typing into them. A text nobody can read is null and changes nothing.
 */

const MOST_SETS = 20;
const NONE = '–';

/** Runs of equal neighbours: `[8, 8, 5]` as `[[2, 8], [1, 5]]`. */
function runsOf(values: readonly string[]): [number, string][] {
  const runs: [number, string][] = [];
  for (const value of values) {
    const last = runs.at(-1);
    if (last && last[1] === value) last[0] += 1;
    else runs.push([1, value]);
  }
  return runs;
}

/** `8-10` as the page writes it, with an en dash. */
const shown = (reps: string): string => reps.replace(/^(\d+)-(\d+)$/, '$1–$2');

function targetText(set: PlannedSet, input: string): string {
  if (input !== 'distance') return shown(planText(set.reps?.trim() ?? ''));
  const distance = set.meters ? formatMeters(set.meters) : '';
  const time = set.seconds ? formatClock(set.seconds) : '';
  return distance && time ? t('{distance} in {time}', { distance, time }) : distance || time;
}

/** The working sets: `2 × 8–10, 1 × AMRAP`; empty without any. */
export function workingText(slot: SlotDocument): string {
  const cardio = cardioText(slot);
  if (cardio !== null) return cardio;
  const targets = slotSets(slot).working.map((set) => targetText(set, slot.input ?? 'numeric'));
  return runsOf(targets)
    .map(([count, target]) => (target === '' ? countOfSets(count) : `${count} × ${target}`))
    .join(', ');
}

/** One value when every set has the same, else each set's own; empty when none has any. */
function perSetText(values: readonly (string | null)[]): string {
  if (values.every((value) => value === null)) return '';
  const texts = values.map((value) => value ?? NONE);
  return texts.every((text) => text === texts[0]) ? texts[0]! : texts.join(', ');
}

/** The effort each working set aims for, on the lifter's scale. */
export const rirText = (slot: SlotDocument, scale: EffortScale = 'rir'): string =>
  perSetText(
    slotSets(slot).working.map((set) =>
      set.rir == null ? null : String(showEffort(set.rir, scale)),
    ),
  );

export const restsText = (slot: SlotDocument): string =>
  perSetText(slotSets(slot).working.map((set) => (set.rest ? formatClock(set.rest) : null)));

/** The percentage of the maximum each working set is planned at. */
export const percentsText = (slot: SlotDocument): string =>
  perSetText(
    slotSets(slot).working.map((set) => {
      const target = readPercent(set.percent);
      return target && shareText(target);
    }),
  );

const TYPE_NAME: Record<string, string> = {
  drop: t('drop'),
  partial: t('partials'),
  hold: t('hold'),
  myoRep: t('myo-rep'),
  extension: t('extension'),
};

export const setTypeName = (type: string): string => TYPE_NAME[type] ?? type;

/** The sets after the working ones: `2 × drop, 1 × hold`. */
export const intensityText = (slot: SlotDocument): string =>
  runsOf(slotSets(slot).intensity.map((set) => setTypeName(setTypeOf(set))))
    .map(([count, name]) => `${count} × ${name}`)
    .join(', ');

export function parseWarmups(text: string): SlotChange | null {
  const typed = text.trim();
  if (typed !== '' && !/^\d{1,2}$/.test(typed)) return null;
  const count = Number(typed);
  return count > MOST_SETS ? null : (slot) => setWarmupCount(slot, count);
}

interface Run {
  /** Sets in the run; null for as many as there are. */
  count: number | null;
  /** Their target; null keeps the one they have. */
  reps: string | null;
}

function parseRun(text: string): Run | null {
  const counted = /^(\d{1,2})\s*(?:[x×*]\s*(.*)|sets?)$/i.exec(text);
  const reps = (counted ? (counted[2] ?? '') : text)
    .trim()
    .replace(/^(\d+)\s*[-–—]\s*(\d+)$/, '$1-$2');
  if (counted === null) return { count: null, reps };
  const count = Number(counted[1]);
  return count < 1 || count > MOST_SETS ? null : { count, reps: reps === '' ? null : reps };
}

/**
 * `3x8-10`, `1 x 5, 3 x 8`, `4 sets`; `8-12` alone is the target of every set there is. Effort and
 * rest stay with their set, a new set takes them from the last one.
 */
export function parseWorking(text: string): SlotChange | null {
  const chunks = text
    .split(/[,;+\n]/)
    .map((chunk) => chunk.trim())
    .filter((chunk) => chunk !== '');
  const runs = chunks.map(parseRun);
  if (runs.length === 0 || runs.includes(null)) return null;
  const known = runs as Run[];
  if (known.reduce((sum, run) => sum + (run.count ?? 1), 0) > MOST_SETS) return null;
  return (slot) => {
    const old = slotSets(slot).working;
    const working: PlannedSet[] = [];
    for (const { count, reps } of known) {
      const sets = count ?? (known.length === 1 ? Math.max(1, old.length) : 1);
      for (let index = 0; index < sets; index += 1) {
        const like = old[working.length] ?? old.at(-1) ?? { type: 'working' };
        working.push(reps === null ? { ...like } : withReps(like, reps));
      }
    }
    return withSets(slot, { working });
  };
}

/** Values for each set in turn, the last one for the sets after it; null when one is unreadable. */
function parseList<T>(text: string, parse: (part: string) => T | undefined): (T | null)[] | null {
  if (text.trim() === '') return [null];
  const parts = text.split(/[,;]\s*|\s+(?=[\d–—-])/).map((part) => part.trim());
  const values = parts.map((part) => (/^[–—-]?$/.test(part) ? null : parse(part)));
  return values.includes(undefined) ? null : (values as (T | null)[]);
}

const eachSet =
  <T>(values: (T | null)[], change: (set: PlannedSet, value: T | null) => PlannedSet): SlotChange =>
  (slot) =>
    withSets(slot, {
      working: slotSets(slot).working.map((set, index) =>
        change(set, values[Math.min(index, values.length - 1)] ?? null),
      ),
    });

/** `1` for every set, `2, 1, 0` for each in turn, nothing for no target; on the lifter's scale. */
export function parseRir(text: string, scale: EffortScale = 'rir'): SlotChange | null {
  const values = parseList(text, (part) =>
    /^(10|\d)([.,]5)?$/.test(part) ? storeEffort(Number(part.replace(',', '.')), scale) : undefined,
  );
  return values && eachSet(values, withRir);
}

/**
 * `75` or `75-80` for every set, `75, 80, 85` for each in turn. A comma right before a digit is a
 * decimal one, `72,5`, unless a whole percentage follows it: `75,80`.
 */
export function parsePercents(text: string): SlotChange | null {
  const parts = text.split(/\s*;\s*|,\s+|,(?=\d{2,3}(?!\d))/).map((part) => part.trim());
  const values = parts.map((part) => {
    if (/^[–—-]?$/.test(part)) return null;
    const target = readPercent(part.replace('—', '-'));
    return target ? percentLabel(target) : undefined;
  });
  return values.includes(undefined) ? null : eachSet(values as (string | null)[], withPercent);
}

/** `2:00`, `90`, `90s`, `2 min`; a bare number up to ten is minutes. Undefined when unreadable. */
export function parseSeconds(text: string): number | undefined {
  const typed = text.trim().toLowerCase();
  const clock = /^(\d{1,2}):([0-5]\d)$/.exec(typed);
  if (clock) return Number(clock[1]) * 60 + Number(clock[2]);
  const [, amount, unit] = /^(\d{1,4}(?:\.\d)?)\s*(s|sec|m|min)?$/.exec(typed) ?? [];
  if (amount === undefined) return undefined;
  const value = Number(amount);
  const minutes = unit ? unit.startsWith('m') : value <= 10;
  return Math.round(minutes ? value * 60 : value);
}

export function parseRests(text: string): SlotChange | null {
  const values = parseList(text.replace(/(\d)\s+(s|sec|m|min)\b/gi, '$1$2'), parseSeconds);
  return values && eachSet(values, withRest);
}
