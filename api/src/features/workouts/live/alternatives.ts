import type { UserScope, UserTransaction } from '../../../db/user-scope.js';
import { missingEquipment } from '../../../engine/library/equipment-needs.js';
import { gymItemsOf } from '../../../engine/library/gym-items.js';
import { rankSubstitutes, type Candidate } from '../../../engine/library/substitutes.js';
import { resolveProgramDay, type JsonRecord } from '../../../engine/plan/program-day.js';
import { slotIdOf } from '../../../engine/workout/sheet-types.js';
import type { DecodedRow } from '../../../model/decode.js';
import { ApiError } from '../../../plugins/api-error.js';
import type { WorkoutsRepository } from '../workouts.repository.js';
import type { ExerciseAlternatives } from './alternatives.schemas.js';
import type { PlanSources } from './lasting.js';
import { sheetsOf, type SheetDeps } from './live-sheet.js';

/** What to do in a slot instead of its exercise (the app's alternatives sheet). */

/** How many exercises are suggested: more when the one done now is not possible in the gym. */
const FEW_SUGGESTIONS = 4;
const MANY_SUGGESTIONS = 6;

interface CatalogExercise extends Candidate {
  substitution_ids: readonly string[];
  movement_id: string | null;
  thumbnail_url: string | null;
}

export interface AlternativesDeps extends Pick<SheetDeps, 'live' | 'workoutPlan'>, PlanSources {
  scope: UserScope;
  reads: WorkoutsRepository;
  /** Every exercise the lifter can choose from. */
  exercises(trx: UserTransaction): Promise<CatalogExercise[]>;
  activeGym(
    trx: UserTransaction,
  ): Promise<{ id: string; name: string; equipment: readonly string[] } | null>;
}

export interface AlternativesService {
  /** Null when there is no such workout. */
  of(userId: string, workoutId: string, slotId: string): Promise<ExerciseAlternatives | null>;
}

/** The slot as the program itself has it, without the lifter's changes; null for a free workout. */
async function baseSlotOf(
  deps: AlternativesDeps,
  trx: UserTransaction,
  { data }: DecodedRow<'workouts'>,
  slotId: string,
): Promise<JsonRecord | null> {
  const { plan, program_id, week_number, day_id } = data;
  if (plan !== null || program_id === null || week_number === null || day_id === null) return null;
  const run = await deps.run(trx, program_id);
  const day = run === null ? null : resolveProgramDay(run.document, week_number, day_id);
  return day?.slots.find((slot) => slotIdOf(slot) === slotId) ?? null;
}

const idsOf = (value: unknown): string[] | null =>
  Array.isArray(value) ? value.filter((id): id is string => typeof id === 'string') : null;

interface Slot {
  /** The exercise done in it now. */
  current: string;
  /** The slot of the plan, the program's own where there is a program. */
  slot: JsonRecord;
  original: string | null;
}

/** The program's own exercise when another is done, then the alternatives the plan names. */
function namedByPlan({ current, slot, original }: Slot, byId: Map<string, CatalogExercise>) {
  const named = idsOf(slot['subs']) ?? byId.get(String(slot['exercise']))?.substitution_ids ?? [];
  const ids = [...new Set([original ?? current, ...named])].filter((id) => id !== current);
  return ids.flatMap((id) => {
    const exercise = byId.get(id);
    // A deleted exercise is not offered, but the program's own is the way back to the plan.
    return exercise === undefined || (exercise.is_archived && id !== original) ? [] : [exercise];
  });
}

/** What is done in a slot of a workout; null when there is no such workout. */
async function slotOf(
  deps: AlternativesDeps,
  trx: UserTransaction,
  workoutId: string,
  slotId: string,
): Promise<Slot | null> {
  const tree = await deps.reads.get(trx, workoutId);
  if (tree === null) return null;
  const plan = await deps.workoutPlan(trx, tree.workout);
  const sheet = sheetsOf(tree, plan).find((s) => s.slot !== null && slotIdOf(s.slot) === slotId);
  if (sheet?.slot == null)
    throw new ApiError(404, 'exercise_not_in_workout', 'The workout has no such slot');
  const base = await baseSlotOf(deps, trx, tree.workout, slotId);
  const original = typeof base?.['exercise'] === 'string' ? base['exercise'] : null;
  return { current: sheet.exerciseId, slot: base ?? sheet.slot, original };
}

interface Around {
  all: readonly CatalogExercise[];
  trained: ReadonlySet<string>;
  /** What the gym has; null without a gym. */
  items: ReadonlySet<string> | null;
}

function choicesOf(slot: Slot, { all, trained, items }: Around) {
  const byId = new Map(all.map((exercise) => [exercise.id, exercise]));
  const missingOf = (e: CatalogExercise) => (items === null ? [] : missingEquipment(e, items));
  const choice = (exercise: CatalogExercise) => {
    const { id, name, primary_muscles, equipment, movement_id, thumbnail_url } = exercise;
    const known = { exercise_id: id, name, movement_id, equipment: [...equipment] };
    const missing = missingOf(exercise);
    return {
      ...known,
      primary_muscles: [...primary_muscles],
      ...{ thumbnail_url, trained: trained.has(id), missing },
    };
  };
  const planned = namedByPlan(slot, byId);
  const current = byId.get(slot.current);
  const like = (slot.original === null ? undefined : byId.get(slot.original)) ?? current;
  const isMissing = current !== undefined && missingOf(current).length > 0;
  const except = new Set([slot.current, ...planned.map(({ id }) => id)]);
  const limit = isMissing ? MANY_SUGGESTIONS : FEW_SUGGESTIONS;
  const options = { gym: items, trained, except, limit };
  return {
    current: current === undefined ? null : choice(current),
    planned: planned.map(choice),
    suggested: like === undefined ? [] : rankSubstitutes(like, all, options).map(choice),
  };
}

export function createAlternativesService(deps: AlternativesDeps): AlternativesService {
  return {
    of: (userId, workoutId, slotId) =>
      deps.scope(userId, async (trx) => {
        const slot = await slotOf(deps, trx, workoutId, slotId);
        if (slot === null) return null;
        const gym = await deps.activeGym(trx);
        const around = {
          all: await deps.exercises(trx),
          trained: await deps.live.trained(trx),
          items: gym === null ? null : gymItemsOf(gym.equipment),
        };
        return {
          gym: gym === null ? null : { id: gym.id, name: gym.name },
          original_exercise_id: slot.original,
          ...choicesOf(slot, around),
        };
      }),
  };
}
