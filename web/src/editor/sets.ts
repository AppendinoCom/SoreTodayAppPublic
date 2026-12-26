import { isSession, sessionText } from '../cardio/slotText';
import { cloneJson, jsonEqual } from '../lib/json';
import { effortText, type EffortShown } from '../prefs/effort';
import {
  INTENSITY_TYPES,
  isIntensityType,
  type Loose,
  type PlannedSet,
  type SlotDocument,
} from './model';
import { percentWords, type PercentWords } from './percent';
import { planText } from '../text/planTexts';
import { t } from '../text/text';

export interface SlotSets {
  warmups: PlannedSet[];
  working: PlannedSet[];
  intensity: PlannedSet[];
}

export const setTypeOf = (set: PlannedSet): string => set.type ?? 'working';

function decodeSets(value: unknown, forcedType?: string): PlannedSet[] {
  if (!Array.isArray(value)) return [];
  const result: PlannedSet[] = [];
  for (const entry of value) {
    if (entry === null || typeof entry !== 'object') continue;
    const raw = entry as PlannedSet;
    const repeat = typeof raw.x === 'number' && raw.x > 0 ? Math.floor(raw.x) : 1;
    const set: PlannedSet = { ...raw };
    delete set.x;
    if (forcedType) set.type = forcedType;
    else if (set.type === undefined) set.type = 'working';
    for (let index = 0; index < repeat; index += 1) result.push(cloneJson(set));
  }
  return result;
}

/** The slot's sets in the three groups the editor shows them in. */
export function slotSets(slot: SlotDocument): SlotSets {
  const warmups = decodeSets(slot.warmups, 'warmup');
  const middle = decodeSets(slot.sets);
  const extensions = decodeSets(slot.extensions);
  return {
    warmups: [...warmups, ...middle.filter((set) => setTypeOf(set) === 'warmup')],
    working: middle.filter((set) => setTypeOf(set) === 'working'),
    intensity: [...middle.filter((set) => isIntensityType(setTypeOf(set))), ...extensions],
  };
}

/** Encodes one set the way the app writes it (`PlannedSet.toJson`). */
export function encodeSet(set: PlannedSet, omitWarmupType = false): PlannedSet {
  const type = setTypeOf(set);
  const out: PlannedSet = { ...set };
  if (omitWarmupType || type === 'working') delete out.type;
  else out.type = type;
  for (const key of Object.keys(out) as (keyof PlannedSet)[]) {
    const value = out[key];
    if (value === undefined || value === null || value === '') delete out[key];
  }
  return out;
}

/** Runs of identical sets are written once with a repeat count `x`. */
function encodeSets(sets: PlannedSet[], omitWarmupType = false): PlannedSet[] {
  const encoded: PlannedSet[] = [];
  let run = 0;
  for (const set of sets) {
    const json = encodeSet(set, omitWarmupType);
    if (run > 0 && jsonEqual(encoded[encoded.length - 1], json)) {
      run += 1;
      continue;
    }
    if (run > 1) encoded[encoded.length - 1] = { x: run, ...encoded[encoded.length - 1] };
    encoded.push(json);
    run = 1;
  }
  if (run > 1) encoded[encoded.length - 1] = { x: run, ...encoded[encoded.length - 1] };
  return encoded;
}

/** Writes the three set groups back into the slot document, keeping every other field. */
export function withSets(slot: SlotDocument, groups: Partial<SlotSets>): SlotDocument {
  const current = slotSets(slot);
  const warmups = groups.warmups ?? current.warmups;
  const working = groups.working ?? current.working;
  const intensity = groups.intensity ?? current.intensity;
  const next: SlotDocument = { ...slot };
  delete next.warmups;
  delete next.sets;
  delete next.extensions;
  const encodedWarmups = encodeSets(warmups, true);
  const encodedWorking = encodeSets(working);
  const encodedIntensity = encodeSets(intensity);
  if (encodedWarmups.length > 0) next.warmups = encodedWarmups;
  if (encodedWorking.length > 0) next.sets = encodedWorking;
  if (encodedIntensity.length > 0) next.extensions = encodedIntensity;
  return next;
}

/** A merge patch of one set; null clears a field. A warm-up never keeps a RIR. */
export function patchSet(set: PlannedSet, patch: Loose): PlannedSet {
  const next: PlannedSet = { ...set };
  for (const [key, value] of Object.entries(patch)) {
    if (value === null || value === undefined) delete next[key as keyof PlannedSet];
    else next[key as keyof PlannedSet] = value as never;
  }
  if (setTypeOf(next) === 'warmup') delete next.rir;
  return next;
}

export function withReps(set: PlannedSet, text: string): PlannedSet {
  return patchSet(set, { reps: text.trim() === '' ? null : text });
}

export function withRir(set: PlannedSet, rir: number | null): PlannedSet {
  return patchSet(set, { rir });
}

/** `75`, `75-80` or null for none, as `readPercent` has read it. */
export function withPercent(set: PlannedSet, percent: string | null): PlannedSet {
  return patchSet(set, { percent });
}

export function withRest(set: PlannedSet, seconds: number | null): PlannedSet {
  return patchSet(set, { rest: seconds === null || seconds <= 0 ? null : seconds });
}

export function newSlot(id: string, exerciseId: string, inputMode = 'numeric'): SlotDocument {
  const base: SlotDocument = { id, exercise: exerciseId };
  if (inputMode === 'distance') {
    return withSets(
      { ...base, input: 'distance' },
      { working: [{ type: 'working' }], warmups: [], intensity: [] },
    );
  }
  const set: PlannedSet =
    inputMode === 'numeric'
      ? { type: 'working', reps: '8-12', rest: 120 }
      : { type: 'working', rest: 120 };
  const slot: SlotDocument = inputMode === 'numeric' ? base : { ...base, input: inputMode };
  return withSets(slot, { working: [set, { ...set }, { ...set }], warmups: [], intensity: [] });
}

export function setWarmupCount(slot: SlotDocument, count: number): SlotDocument {
  const warmups = slotSets(slot).warmups;
  const wanted = Math.max(0, count);
  const template: PlannedSet = warmups[warmups.length - 1] ?? { type: 'warmup' };
  return withSets(slot, {
    warmups: [
      ...warmups.slice(0, wanted),
      ...Array.from({ length: Math.max(0, wanted - warmups.length) }, () => cloneJson(template)),
    ],
  });
}

export function addWorkingSet(slot: SlotDocument): SlotDocument {
  const working = slotSets(slot).working;
  const last = working[working.length - 1] ?? { type: 'working' };
  return withSets(slot, { working: [...working, cloneJson(last)] });
}

export function updateWorkingSet(slot: SlotDocument, index: number, set: PlannedSet): SlotDocument {
  const working = [...slotSets(slot).working];
  working[index] = patchSet(set, { type: 'working' });
  return withSets(slot, { working });
}

export function removeWorkingSet(slot: SlotDocument, index: number): SlotDocument {
  const working = [...slotSets(slot).working];
  working.splice(index, 1);
  return withSets(slot, { working });
}

export function setRirOfAll(slot: SlotDocument, rir: number | null): SlotDocument {
  return withSets(slot, { working: slotSets(slot).working.map((set) => withRir(set, rir)) });
}

export function setRestOfAll(slot: SlotDocument, seconds: number | null): SlotDocument {
  return withSets(slot, { working: slotSets(slot).working.map((set) => withRest(set, seconds)) });
}

export function newIntensitySet(type: string): PlannedSet {
  if (type === 'drop') return { type, weightChange: '-25%' };
  if (type === 'hold') return { type, holdSeconds: 30 };
  return { type };
}

export function addIntensitySet(slot: SlotDocument, type: string): SlotDocument {
  if (!(INTENSITY_TYPES as readonly string[]).includes(type)) return slot;
  const intensity = slotSets(slot).intensity;
  const same = [...intensity].reverse().find((set) => setTypeOf(set) === type);
  return withSets(slot, {
    intensity: [...intensity, cloneJson(same ?? newIntensitySet(type))],
  });
}

export function updateIntensitySet(
  slot: SlotDocument,
  index: number,
  set: PlannedSet,
): SlotDocument {
  const intensity = [...slotSets(slot).intensity];
  intensity[index] = set;
  return withSets(slot, { intensity });
}

export function removeIntensitySet(slot: SlotDocument, index: number): SlotDocument {
  const intensity = [...slotSets(slot).intensity];
  intensity.splice(index, 1);
  return withSets(slot, { intensity });
}

export function updateText(
  slot: SlotDocument,
  field: 'note' | 'restNote',
  text: string,
): SlotDocument {
  const next: SlotDocument = { ...slot };
  if (text.trim() === '') delete next[field];
  else next[field] = text;
  return next;
}

export function withInputMode(slot: SlotDocument, mode: string): SlotDocument {
  const next: SlotDocument = { ...slot };
  if (mode === 'numeric') delete next.input;
  else next.input = mode;
  return next;
}

export function withExercise(
  slot: SlotDocument,
  exerciseId: string,
  inputMode = 'numeric',
): SlotDocument {
  const next: SlotDocument = { ...slot, exercise: exerciseId };
  delete next.note;
  delete next.subs;
  delete next.percentOf;
  return withInputMode(next, inputMode);
}

export function withSuperset(
  slot: SlotDocument,
  group: string | null,
  rest?: number | null,
): SlotDocument {
  const next: SlotDocument = { ...slot };
  if (group === null) {
    delete next.superset;
    delete next.supersetRest;
  } else {
    next.superset = group;
    if (rest !== undefined) {
      if (rest === null || rest <= 0) delete next.supersetRest;
      else next.supersetRest = rest;
    }
  }
  return next;
}

/** Decodes the raw slot for reading; keeps the original object untouched. */
export function slotSetCounts(slot: SlotDocument): {
  warmups: number;
  working: number;
  intensity: number;
} {
  const groups = slotSets(slot);
  return {
    warmups: groups.warmups.length,
    working: groups.working.length,
    intensity: groups.intensity.length,
  };
}

/** The sets that count as work: all but warm-ups and the parts of a cardio session. */
export function slotWorkSets(slot: SlotDocument): number {
  const { working, intensity } = slotSets(slot);
  return [...working, ...intensity].filter((set) => !set.cardio).length;
}

/** What a cardio exercise just added reads as, until its session is built. */
const NO_SESSION = t('No target yet');

/** The session of a cardio exercise in short; null for one of plain sets by time or distance. */
export function cardioText(slot: SlotDocument): string | null {
  if (slot.input !== 'distance') return null;
  const { warmups, working, intensity } = slotSets(slot);
  const sets = [...warmups, ...working, ...intensity] as Parameters<typeof sessionText>[0];
  if (isSession(sets)) return sessionText(sets);
  return sets.some(({ seconds, meters }) => seconds || meters) ? null : NO_SESSION;
}

/** The effort every one of the sets aims for, on the scale it shows on; null when they differ. */
export function commonEffort(sets: readonly PlannedSet[], effort: EffortShown): string | null {
  const [only, ...others] = new Set(sets.flatMap((set) => set.rir ?? []));
  return effort === null || only === undefined || others.length > 0
    ? null
    : effortText(only, effort);
}

/** The words for a percentage where neither its weight nor the names of exercises are at hand. */
const PLAIN_PERCENT = percentWords();

/**
 * The working sets in short: "3 × 8-10 · 75% 1RM · RIR 1", with the effort only when it is the
 * same.
 */
export function describeTargets(
  slot: SlotDocument,
  effort: EffortShown = 'rir',
  percentOf: PercentWords = PLAIN_PERCENT,
): string {
  const cardio = cardioText(slot);
  if (cardio !== null) return cardio;
  const working = slotSets(slot).working;
  const counts = new Map<string, number>();
  for (const set of working) {
    const key = set.reps ?? (set.seconds ? t('{seconds}s', { seconds: set.seconds }) : '—');
    counts.set(key, (counts.get(key) ?? 0) + 1);
  }
  const parts = [...counts.entries()].map(([reps, count]) => `${count} × ${planText(reps)}`);
  const aim = commonEffort(working, effort);
  return [parts.join(', ') || t('No working sets'), percentOf(slot), aim]
    .filter(Boolean)
    .join(' · ');
}

/** `describeTargets` and the rest between the sets. */
export function describeSets(
  slot: SlotDocument,
  effort: EffortShown = 'rir',
  percentOf: PercentWords = PLAIN_PERCENT,
): string {
  const rest = slotSets(slot).working.find((set) => set.rest !== undefined)?.rest;
  const targets = describeTargets(slot, effort, percentOf);
  return rest ? `${targets} · ${t('{seconds}s rest', { seconds: rest })}` : targets;
}
