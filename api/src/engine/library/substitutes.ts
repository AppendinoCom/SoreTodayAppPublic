import { muscleMatches } from '../stats/muscles.js';
import { gymFitOf } from './equipment-needs.js';
import {
  equipmentClassOf,
  isStrengthExercise,
  movementOf,
  type RankedExercise,
} from './movement.js';

/**
 * What can stand in for an exercise (the app's `substitutes.dart` and `exercise_rank.dart`): the
 * same muscle, possible in the gym, the same movement and the plainer exercise first.
 */

const EQUIPMENT_WEIGHT: Readonly<Record<string, number>> = {
  barbell: 1.0,
  dumbbell: 1.0,
  cable: 0.95,
  machine: 0.95,
  'sled-machine': 1.0,
  'ez-bar': 0.9,
  'trap-bar': 0.9,
  bodyweight: 0.8,
  'smith-machine': 0.75,
  kettlebell: 0.7,
  'added-weight': 0.6,
  band: 0.55,
  'ab-wheel': 0.6,
  'stability-ball': 0.35,
  'medicine-ball': 0.35,
  bosu: 0.3,
  rope: 0.3,
  other: 0.2,
};

/** Gymnastic feats and stunts: nothing to hand a lifter unasked. */
const FEAT =
  /\b(planche|maltese|lever|muscle[- ]up|handstand|flag|impossible|korean|skin the cat|one arm chin|archer|clap|plyo|superman|kipping|stalder|pistol|jefferson|zercher|frankenstein|guillotine|bradford)\b/;

/** Marks of a variant of a plainer exercise. */
const VARIANT =
  /\b(one arm|one leg|single|alternate|alternating|assisted|kneeling|jump|isometric|wall|towel|suspended|ring|weighted|twisting|speed|reverse[- ]grip|wide[- ]grip|close[- ]grip|narrow|floor|ball|bosu|squatting|lying|prone|supine|decline|rear|behind|side)\b/;

/** The lifts every gym-goer knows, as the bundled library names them. */
const STAPLES: ReadonlySet<string> = new Set([
  // Chest
  'barbell bench press',
  'dumbbell bench press',
  'barbell incline bench press',
  'dumbbell incline bench press',
  'machine chest press',
  'push-up',
  'chest dip',
  'dumbbell fly',
  'cable middle fly',
  'machine seated fly',
  'dumbbell incline fly',
  // Legs
  'barbell full squat',
  'barbell front squat',
  'dumbbell goblet squat',
  'sled 45° leg press',
  'sled hack squat',
  'dumbbell lunge',
  'barbell lunge',
  'walking lunge',
  'split squats',
  'dumbbell single leg split squat',
  'barbell deadlift',
  'barbell romanian deadlift',
  'dumbbell romanian deadlift',
  'trap bar deadlift',
  'hyperextension',
  'barbell glute bridge',
  'machine leg extension',
  'machine lying leg curl',
  'machine seated leg curl',
  'machine standing calf raise',
  'machine seated calf raise',
  'dumbbell standing calf raise',
  'bodyweight standing calf raise',
  'machine seated hip adduction',
  'machine seated hip abduction',
  // Back
  'pull-up',
  'chin-up',
  'cable pulldown',
  'cable bar lateral pulldown',
  'machine front pulldown',
  'barbell bent over row',
  'dumbbell bent over row',
  'dumbbell one arm bent-over row',
  'cable seated row',
  'machine seated row',
  'machine t bar row',
  'inverted row',
  'barbell shrug',
  'dumbbell shrug',
  // Shoulders
  'barbell seated overhead press',
  'dumbbell seated shoulder press',
  'dumbbell standing overhead press',
  'machine shoulder press',
  'dumbbell arnold press',
  'dumbbell lateral raise',
  'cable lateral raise',
  'machine lateral raise',
  'dumbbell front raise',
  'dumbbell reverse fly',
  'machine seated reverse fly',
  'dumbbell rear lateral raise',
  // Arms
  'barbell curl',
  'dumbbell biceps curl',
  'dumbbell hammer curl',
  'ez barbell curl',
  'cable curl',
  'dumbbell incline curl',
  'barbell preacher curl',
  'machine preacher curl',
  'cable pushdown',
  'triceps dip',
  'barbell lying triceps extension',
  'dumbbell lying triceps extension',
  'barbell close-grip bench press',
  'diamond push-up',
  'machine triceps extension',
  'barbell wrist curl',
  // Core
  'crunch floor',
  'hanging leg raise',
  'cable kneeling crunch',
  'reverse crunch',
  'air bike',
  'russian twist',
  'decline crunch',
  'dead bug',
]);

/** By the number of words in the name: the plainer the name, the plainer the exercise. */
const LENGTH_SCORE = [1, 1, 1, 0.9, 0.65, 0.45];

/** How much of a staple an exercise is, from 1.6 down to 0. */
export function stapleScore(exercise: RankedExercise): number {
  const name = exercise.name.toLowerCase();
  if (STAPLES.has(name)) return 1.6;
  const plain = name.replace(/\([^)]*\)/g, ' ');
  const count = plain.split(/\s+/).filter((word) => word !== '').length;
  let score = LENGTH_SCORE[count] ?? 0.25;
  if (plain.length !== name.length) score *= 0.6;
  score *= EQUIPMENT_WEIGHT[exercise.equipment[0] ?? ''] ?? 0.6;
  if (['pull-up-bar', 'dip-station'].some((id) => exercise.equipment.includes(id))) score *= 1.2;
  if (FEAT.test(name)) score *= 0.25;
  else if (VARIANT.test(name)) score *= 0.6;
  if (movementOf(exercise) === 'other') score *= 0.4;
  // What a program or the lifter chose is worth more than a guess.
  return exercise.source === 'library' ? score : score * 1.15;
}

export interface Candidate extends RankedExercise {
  is_archived: boolean;
  library_id: string | null;
}

/** A name of a whole region (`Back`) shares with every muscle of it. */
const sharesPrimaryMuscle = (a: RankedExercise, b: RankedExercise): boolean =>
  a.primary_muscles.some((mine) =>
    b.primary_muscles.some((theirs) => muscleMatches(mine, theirs) || muscleMatches(theirs, mine)),
  );

/** Without deleted ones and the library twin of an exercise the lifter has; a trained twin stays. */
export function browsable<T extends Candidate>(
  all: readonly T[],
  trained: ReadonlySet<string>,
): T[] {
  const taken = new Set(
    all.flatMap((e) =>
      e.source !== 'library' && !e.is_archived && e.library_id !== null ? [e.library_id] : [],
    ),
  );
  return all.filter(
    (e) =>
      !e.is_archived &&
      (e.source !== 'library' ||
        e.library_id === null ||
        !taken.has(e.library_id) ||
        trained.has(e.id)),
  );
}

export interface SubstituteOptions {
  /** What the gym has, as catalogue items; null rules nothing out. */
  gym: ReadonlySet<string> | null;
  trained: ReadonlySet<string>;
  except: ReadonlySet<string>;
  limit: number;
}

export function rankSubstitutes<T extends Candidate>(
  original: Candidate,
  catalogue: readonly T[],
  { gym, trained, except, limit }: SubstituteOptions,
): T[] {
  const family = movementOf(original);
  const loading = equipmentClassOf(original);
  const wantsStrength = isStrengthExercise(original);
  const fits = (candidate: T) =>
    candidate.id !== original.id &&
    !except.has(candidate.id) &&
    sharesPrimaryMuscle(original, candidate) &&
    gymFitOf(candidate, gym) === 'possible' &&
    (!wantsStrength || isStrengthExercise(candidate));
  const scoreOf = (candidate: T) =>
    stapleScore(candidate) +
    (family !== 'other' && movementOf(candidate) === family ? 4 : 0) +
    (loading !== null && equipmentClassOf(candidate) === loading ? 1 : 0) +
    (trained.has(candidate.id) ? 2 : 0);
  return browsable(catalogue, trained)
    .filter(fits)
    .map((exercise) => ({ exercise, score: scoreOf(exercise) }))
    .sort((a, b) => b.score - a.score || (a.exercise.name < b.exercise.name ? -1 : 1))
    .slice(0, limit)
    .map(({ exercise }) => exercise);
}
