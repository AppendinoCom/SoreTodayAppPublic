import { liveRow } from '../../../db/row-writer.js';
import {
  calendarOf,
  CALENDAR_SETTINGS,
  localDay,
} from '../../../engine/calendar/lifter-calendar.js';
import { isRecord, resolveRunDay, type JsonRecord } from '../../../engine/plan/program-day.js';
import { readinessPlanKey } from '../../../engine/wellness/readiness-plan.js';
import {
  removedAfterUndo,
  undonePatches,
  undoneSlots,
} from '../../../engine/wellness/readiness-undo.js';
import { ROW_DATA, type RowDataOf } from '../../../model/rows.js';
import { ownPlan, runDay, type ChangeContext, type Rows } from './change-context.js';

type WorkoutChange = Partial<RowDataOf<'workouts'>>;
type Mark = NonNullable<RowDataOf<'workouts'>['readiness']>;

/** The program's day as the run plans it, without what this workout changed; null when gone. */
async function plannedSlots(context: ChangeContext): Promise<JsonRecord[] | null> {
  const day = runDay(context);
  const run = day === null ? null : await context.deps.run(context.trx, day.program_id);
  if (day === null || run === null) return null;
  const at = { cycle: day.cycle, weekNumber: day.week_number, dayId: day.day_id };
  return resolveRunDay(run.document, run.changes, at)?.slots ?? null;
}

/** The plan of the workout as it was before it was eased. */
async function planBack(context: ChangeContext, mark: Mark): Promise<WorkoutChange> {
  const { plan, slot_patches } = context.workout.data;
  if (context.isFree) {
    if (!isRecord(plan)) return {};
    const own = ownPlan(context.workout);
    return { plan: { ...own, slots: undoneSlots(own.slots, mark) } } as unknown as WorkoutChange;
  }
  const slots = await plannedSlots(context);
  if (slots === null) return {};
  const patches = undonePatches(slots, (slot_patches ?? {}) as Record<string, JsonRecord>, mark);
  const isEmpty = Object.keys(patches).length === 0;
  return { slot_patches: isEmpty ? null : patches } as WorkoutChange;
}

/** The exercises with the working sets the mark took out back in them. */
function setsBack(context: ChangeContext, { removed = {} }: Mark): Rows {
  return Object.entries(removed).flatMap(([slotId, ours]) => {
    const row = context.tree.exercises.find(({ exercise }) => exercise.data.slot_id === slotId);
    if (row === undefined) return [];
    const { exercise_id, slot_id, removed_sets } = row.exercise.data;
    const { working = [], ...others } = removed_sets ?? {};
    const left = removedAfterUndo(working, ours);
    const all = { ...others, ...(left.length > 0 && { working: left }) };
    const change = { removed_sets: Object.keys(all).length > 0 ? all : null };
    return context.exerciseWith({ exercise_id, slot_id }, change).rows;
  });
}

/** The answer of the day becomes *Train as planned*, so nothing eases another workout of it. */
async function answerRows({ deps, trx, workout, at, moment }: ChangeContext): Promise<Rows> {
  const calendar = calendarOf(await deps.settings(trx, Object.values(CALENDAR_SETTINGS)));
  const key = readinessPlanKey(localDay(workout.data.started_at, calendar));
  const answer = (await deps.settings(trx, [key])).get(key);
  if (!isRecord(answer)) return [];
  const value = { ...answer, choice: 'asPlanned', auto: false, at };
  return [liveRow('settings', key, moment(), ROW_DATA.settings.parse({ value }))];
}

/**
 * Takes back what the day's Readiness did to the workout (the app's `ReadinessApplier.undo`): the
 * sets it took out, the rep in reserve it added, the cardio it made easier and the held weights.
 * What is logged stays.
 */
export async function undoReadiness(context: ChangeContext): Promise<void> {
  const mark = context.workout.data.readiness;
  if (mark === null) return;
  await context.write([
    ...context.workoutWith({ ...(await planBack(context, mark)), readiness: null }),
    ...setsBack(context, mark),
    ...(await answerRows(context)),
  ]);
}
