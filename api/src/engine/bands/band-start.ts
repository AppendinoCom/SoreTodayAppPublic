import type { PlannedSet } from '../plan/planned-sets.js';
import type { DoneSet } from '../workout/sheet-types.js';
import { bandRoleOf, type BandedExercise } from './band-role.js';
import { choiceTipOf } from './choice-progress.js';
import { difficultyOf, easiestFirst, placeOf, type ChoiceScale } from './choice-scale.js';
import { NO_BAND } from './gym-bands.js';

/** Which band a session starts from, and who still needs one (the app's `band_smart.dart`). */

/** Fewer reps than this on every set of the last session: not done properly unassisted yet. */
const UNASSISTED_REPS = 3;

/** An exercise in one earlier workout. */
export interface BandSession {
  exerciseId: string;
  at: string;
  sets: readonly DoneSet[];
}

const baseName = (name: string): string =>
  name
    .toLowerCase()
    .replaceAll(/\b(band|banded|assisted|assist)\b/g, '')
    .replaceAll(/[^a-z0-9]/g, '');

/**
 * The band-assisted exercise that stands for `exercise`: one whose name is the same once "band"
 * and "assisted" are left out ("Band Assisted Pull-Up" for "Pull-Up").
 */
export function assistedVariantOf<E extends BandedExercise & { id: string }>(
  exercise: E,
  exercises: readonly E[],
): E | null {
  if (bandRoleOf(exercise) !== null) return null;
  const base = baseName(exercise.name);
  const isVariant = (each: E) =>
    each.id !== exercise.id && bandRoleOf(each) === 'assistance' && baseName(each.name) === base;
  return exercises.find(isVariant) ?? null;
}

/** The last session of an exercise with a set other than a warm-up; of two at once the first. */
function lastSession(exerciseId: string, sessions: readonly BandSession[]) {
  let last: { at: number; sets: DoneSet[] } | null = null;
  for (const session of sessions) {
    const sets = session.sets.filter((set) => set.type !== 'warmup');
    const at = Date.parse(session.at);
    if (session.exerciseId !== exerciseId || sets.length === 0) continue;
    if (last === null || at > last.at) last = { at, sets };
  }
  return last;
}

/**
 * Whether the lifter is not doing `exercise` unassisted yet: the assisted variant was trained more
 * lately, or the last session of the exercise itself had under three reps on every set.
 */
export function needsAssistance(
  exerciseId: string,
  variantId: string,
  sessions: readonly BandSession[],
): boolean {
  const plain = lastSession(exerciseId, sessions);
  const assisted = lastSession(variantId, sessions);
  if (assisted !== null && (plain === null || assisted.at > plain.at)) return true;
  const reps = (plain?.sets ?? []).flatMap((set) => set.reps ?? []);
  return reps.length > 0 && reps.every((count) => count < UNASSISTED_REPS);
}

/**
 * The band a session starts from: one step harder than last time's hardest when that reached the
 * top of `planned` with reps to spare, else last time's. The first time the most help, or the
 * lightest band as the load. Null for an empty ladder.
 */
export function startingBand(
  ladder: ChoiceScale,
  exerciseId: string,
  sessions: readonly BandSession[],
  planned: PlannedSet | null,
): string | null {
  const last = lastSession(exerciseId, sessions)?.sets ?? [];
  let hardest: { set: DoneSet; difficulty: number } | null = null;
  for (const set of last) {
    const difficulty = difficultyOf(ladder, set.weightText);
    if (difficulty !== null && (hardest === null || difficulty > hardest.difficulty))
      hardest = { set, difficulty };
  }
  if (hardest === null) return firstBand(ladder);
  const at = placeOf(ladder.values, hardest.set.weightText);
  const again = at === null ? null : (ladder.values[at]?.label ?? null);
  return choiceTipOf(ladder, planned, hardest.set)?.value ?? again;
}

function firstBand(ladder: ChoiceScale): string | null {
  const easiest = easiestFirst(ladder);
  const first =
    ladder.band === 'assistance' ? easiest[0] : easiest.find(({ label }) => label !== NO_BAND);
  return first?.label ?? null;
}
