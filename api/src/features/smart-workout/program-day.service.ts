import { instantNow, liveRow, writeThrough } from '../../db/row-writer.js';
import type { UserTransaction } from '../../db/user-scope.js';
import { adaptedDay } from '../../engine/generator/adapted-day.js';
import { neverPicked } from '../../engine/generator/appeal.js';
import { exerciseUse } from '../../engine/generator/past.js';
import { missingEquipment } from '../../engine/library/equipment-needs.js';
import { gymItemsOf } from '../../engine/library/gym-items.js';
import type { JsonRecord } from '../../engine/plan/program-day.js';
import { ROW_DATA } from '../../model/rows.js';
import { ApiError } from '../../plugins/api-error.js';
import type { AdaptedDayJson, StartAdaptedDay } from './program-day.schemas.js';
import { exerciseOf, gymOf, readFacts, type NamedGym, type SmartDeps } from './smart-facts.js';
import type { SmartExercise, SmartFacts } from './smart-facts.js';

/** Which day of the program; the one up next when left out. */
export interface DayAt {
  week_number?: number | undefined;
  day_id?: string | undefined;
}

/** A day of the active run with everything it plans. */
export interface PlannedDay {
  program_id: string;
  program_name: string;
  cycle: number;
  week_number: number;
  day_id: string;
  day_name: string | null;
  paused: boolean;
  slots: JsonRecord[];
}

export interface SlotSwap {
  slot_id: string;
  exercise_id: string;
  to: string;
}

export interface ProgramDayDeps extends SmartDeps {
  dayPlan(
    trx: UserTransaction,
    at?: { week_number: number; day_id: string },
  ): Promise<PlannedDay | null>;
  /** Opens a day of the running program as a workout, or the one of it already open. */
  startDay(
    userId: string,
    start: { id?: string | undefined; week_number: number; day_id: string },
  ): Promise<{ id: string }>;
  /** Does other exercises in slots of a workout, in that workout only. */
  swapSlots(userId: string, workoutId: string, swaps: readonly SlotSwap[]): Promise<void>;
}

export interface ProgramDayService {
  /** The day made fit for the gym; null when there is no day or nothing to adapt. */
  offer(
    userId: string,
    at: DayAt & { gym_id?: string | undefined },
  ): Promise<AdaptedDayJson | null>;
  /** Starts the day with the swaps in it and answers the workout's id; the program stays as it is. */
  start(userId: string, start: StartAdaptedDay): Promise<string>;
}

const plannedAt = (deps: ProgramDayDeps, trx: UserTransaction, { week_number, day_id }: DayAt) =>
  deps.dayPlan(
    trx,
    week_number === undefined || day_id === undefined ? undefined : { week_number, day_id },
  );

const shown = ({ id, name, movement_id, thumbnail_url }: SmartExercise) => ({
  ...{ exercise_id: id, name, movement_id, thumbnail_url },
});

function swapsFor(facts: SmartFacts, day: PlannedDay, gym: NamedGym): AdaptedDayJson['swaps'] {
  const { exercises, workouts, settings } = facts;
  const items = gymItemsOf(gym.equipment);
  const { swaps } = adaptedDay(day.slots, {
    ...{ exercises, gym, trained: new Set(exerciseUse(workouts).keys()) },
    excluded: neverPicked(settings.taste),
  });
  return swaps.map(({ slotId, original, replacement }) => ({
    slot_id: slotId,
    from: shown(exerciseOf(facts, original.id)),
    to: replacement === null ? null : shown(exerciseOf(facts, replacement.id)),
    missing: missingEquipment(original, items),
  }));
}

/** The offer of the app's `adaptedDayOfferProvider`. */
function offerOf(
  facts: SmartFacts,
  day: PlannedDay | null,
  gym: NamedGym | null,
): AdaptedDayJson | null {
  if (day === null || day.slots.length === 0) return null;
  const swaps = gym === null ? [] : swapsFor(facts, day, gym);
  // A paused program's day can always be trained on its own.
  if (!day.paused && !swaps.some(({ to }) => to !== null)) return null;
  const { slots, paused, ...place } = day;
  return {
    ...{ ...place, is_paused: paused, exercise_count: slots.length, swaps },
    gym: gym === null ? null : { id: gym.id, name: gym.name },
  };
}

const slotIdOf = (slot: JsonRecord): string => String(slot['id']);

/** The swaps asked for, each on a slot of the day and to an exercise the lifter has. */
function checked(facts: SmartFacts, day: PlannedDay, swaps: StartAdaptedDay['swaps']): SlotSwap[] {
  return swaps.map(({ slot_id, exercise_id: to }) => {
    const slot = day.slots.find((each) => slotIdOf(each) === slot_id);
    if (slot === undefined) throw new ApiError(404, 'not_found', 'The day has no such slot');
    return { slot_id, exercise_id: String(slot['exercise']), to: exerciseOf(facts, to).id };
  });
}

/** A paused program's day as a workout of its own: the program stays where it was. */
async function startFree(
  deps: ProgramDayDeps,
  trx: UserTransaction,
  userId: string,
  { id, day, swaps }: { id: string; day: PlannedDay; swaps: readonly SlotSwap[] },
): Promise<void> {
  const standIn = new Map(swaps.map(({ slot_id, to }) => [slot_id, to]));
  const slots = day.slots.map((slot) => ({
    ...slot,
    exercise: standIn.get(slotIdOf(slot)) ?? slot['exercise'],
  }));
  const name = day.day_name ?? day.program_name;
  const at = instantNow(deps.now);
  const plan = { id: day.day_id, name, slots };
  const data = ROW_DATA.workouts.parse({ started_at: at, name, plan });
  await writeThrough(deps.writer, trx, userId, [liveRow('workouts', id, at, data)]);
}

export function createProgramDayService(deps: ProgramDayDeps): ProgramDayService {
  return {
    offer: (userId, { gym_id: gymId, ...at }) =>
      deps.scope(userId, async (trx) => {
        const facts = await readFacts(deps, trx, undefined);
        return offerOf(facts, await plannedAt(deps, trx, at), gymOf(facts, gymId));
      }),
    async start(userId, { id = deps.newId(), swaps: asked, ...at }) {
      const begun = await deps.scope(userId, async (trx) => {
        const facts = await readFacts(deps, trx, undefined);
        // The same start sent again, after an answer that got lost.
        if (facts.workoutIds.has(id)) return null;
        const day = await plannedAt(deps, trx, at);
        if (day === null)
          throw new ApiError(409, 'no_program_day', 'No active program run with such a day');
        const swaps = checked(facts, day, asked);
        if (day.paused) await startFree(deps, trx, userId, { id, day, swaps });
        return { day, swaps };
      });
      if (begun === null || begun.day.paused) return id;
      const { week_number, day_id } = begun.day;
      const workout = await deps.startDay(userId, { id, week_number, day_id });
      await deps.swapSlots(userId, workout.id, begun.swaps);
      return workout.id;
    },
  };
}
