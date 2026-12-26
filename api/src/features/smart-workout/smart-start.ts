import { instantNow, liveRow, writeMoment, writeThrough } from '../../db/row-writer.js';
import type { UserTransaction } from '../../db/user-scope.js';
import { firstTimeNote, sessionTitle } from '../../engine/generator/smart-names.js';
import { smartStart } from '../../engine/generator/start.js';
import { isRecord } from '../../engine/plan/program-day.js';
import { readinessPlanKey } from '../../engine/wellness/readiness-plan.js';
import { ROW_DATA } from '../../model/rows.js';
import { ApiError } from '../../plugins/api-error.js';
import type { SmartDeps, SmartFacts } from './smart-facts.js';
import { workoutOf } from './smart-plan.js';
import type { SmartPlanJson, StartSmart } from './smart-workout.schemas.js';

/** What a workout or a routine takes from a proposal: its plan, as the app writes it. */
export function begun(facts: SmartFacts, plan: SmartPlanJson, id: string) {
  const title = sessionTitle(plan.focus, plan.muscles);
  const { unit } = facts.settings.tips;
  return {
    title,
    ...smartStart(workoutOf(facts, plan), {
      ...{ id, name: `Smart · ${title}` },
      noteOf: (lift) => firstTimeNote(lift, unit),
    }),
  };
}

/** The sets Readiness took out, on exercises of the workout: the lifter can add them back. */
function removedRows(
  deps: SmartDeps,
  workoutId: string,
  { plan, removed }: Pick<ReturnType<typeof begun>, 'plan' | 'removed'>,
) {
  const slots = Array.isArray(plan['slots']) ? plan['slots'].filter(isRecord) : [];
  const at = instantNow(deps.now);
  return Object.entries(removed).map(([slotId, working], position) => {
    const exercise = slots.find((slot) => slot['id'] === slotId)?.['exercise'];
    const place = { workout_id: workoutId, position, exercise_id: exercise, slot_id: slotId };
    const data = ROW_DATA.workout_exercises.parse({ ...place, removed_sets: { working } });
    return liveRow('workout_exercises', deps.newId(), at, data);
  });
}

/** The day's Readiness answer reached a workout, so a second one of the day is as usual. */
function takenAnswer(deps: SmartDeps, facts: SmartFacts, workoutId: string) {
  const key = readinessPlanKey(facts.today);
  const answer = facts.rawSettings.get(key);
  if (!isRecord(answer)) return [];
  const value = { ...answer, applied: true, appliedTo: workoutId };
  const data = ROW_DATA.settings.parse({ value });
  return [liveRow('settings', key, writeMoment(deps.now), data)];
}

export async function startSmart(
  deps: SmartDeps,
  trx: UserTransaction,
  { userId, facts, isManaged }: { userId: string; facts: SmartFacts; isManaged: boolean },
  { id = deps.newId(), plan, planned_session_id: itemId }: StartSmart,
): Promise<string> {
  // The same start sent again, after an answer that got lost.
  if (facts.workoutIds.has(id)) return id;
  if (plan.lifts.length === 0)
    throw new ApiError(409, 'nothing_to_start', 'The workout has no exercises');
  const start = begun(facts, plan, id);
  const at = instantNow(deps.now);
  const data = ROW_DATA.workouts.parse({
    ...{ started_at: at, name: start.plan['name'], plan: start.plan, readiness: start.mark },
  });
  await writeThrough(deps.writer, trx, userId, [
    liveRow('workouts', id, at, data),
    ...removedRows(deps, id, start),
    ...(start.mark === null ? [] : takenAnswer(deps, facts, id)),
  ]);
  const item = [...facts.stored, ...facts.upcoming].find((each) => each.id === itemId);
  // Lifting is matched by its day, as in the app; a later day's needs to be told it was begun early.
  if (item !== undefined && item.day > facts.today && !isManaged)
    await deps.saveItem(trx, userId, {
      ...item,
      document: { ...item.document, workoutId: id },
    });
  return id;
}
