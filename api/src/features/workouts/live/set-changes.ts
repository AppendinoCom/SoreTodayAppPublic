import { deletedRow, liveRow } from '../../../db/row-writer.js';
import { correctMetrics, type CardioMetrics } from '../../../engine/cardio/metrics.js';
import { sameJson } from '../../../engine/cardio/segment.js';
import { withAddedSet, withoutLastSet } from '../../../engine/plan/slot-sets.js';
import type { JsonRecord } from '../../../engine/plan/program-day.js';
import {
  canRemoveLine,
  plannedCountOf,
  removeSetAt,
  setPlacesOf,
} from '../../../engine/workout/set-removal.js';
import { slotIdOf } from '../../../engine/workout/sheet-types.js';
import { ROW_DATA } from '../../../model/rows.js';
import { ApiError } from '../../../plugins/api-error.js';
import { resumeChange } from '../workout-pause.js';
import {
  ownPlan,
  planWith,
  requireSheet,
  type ChangeContext,
  type SetPlace,
} from './change-context.js';

/** Logging, taking back, adding and removing single sets of a workout, as the app does it. */

export interface LoggedValues {
  weight?: number | null | undefined;
  weight_text?: string | null | undefined;
  reps?: number | null | undefined;
  seconds?: number | null | undefined;
  meters?: number | null | undefined;
  rir?: number | null | undefined;
  /** Details of a cardio set: laid over those it has, a null takes its field off. */
  cardio?: Readonly<Record<string, unknown>> | undefined;
}

/** The values of a set as they are stored: what is left out is empty. */
const NO_VALUES = {
  ...{ weight: null, weight_text: null, reps: null },
  ...{ seconds: null, meters: null, rir: null },
};
const storedValues = (values: LoggedValues) =>
  Object.fromEntries(
    Object.entries(NO_VALUES).map(([field, none]) => [
      field,
      values[field as keyof typeof NO_VALUES] ?? none,
    ]),
  ) as typeof NO_VALUES;

/** More sets of one kind than this are a slip, not a plan. */
const MAX_SETS = 50;

const setsAt = (context: ChangeContext, place: SetPlace) =>
  (context.row(place)?.sets ?? []).filter(
    (set) => set.data.type === place.type && set.data.set_index === place.set_index,
  );

/** The slot of a free workout's own plan the exercise is done for. */
const ownSlot = (context: ChangeContext, place: SetPlace): JsonRecord | null =>
  context.isFree ? (requireSheet(context, place).slot ?? null) : null;

const changeSlot = (
  context: ChangeContext,
  slotId: string,
  change: (slot: JsonRecord) => JsonRecord,
) =>
  planWith(
    context,
    ownPlan(context.workout).slots.map((slot) => (slotIdOf(slot) === slotId ? change(slot) : slot)),
  );

const without = <T>(record: Record<string, T> | null, key: string): Record<string, T> =>
  Object.fromEntries(Object.entries(record ?? {}).filter(([name]) => name !== key));

/** Nothing left to say is written as null, as the app writes it. */
const orNull = <T>(record: Record<string, T>): Record<string, T> | null =>
  Object.keys(record).length === 0 ? null : record;

/** A set taken out that is logged after all is in the workout again, or nobody would see it. */
function putBack(context: ChangeContext, { type, set_index, ...place }: SetPlace) {
  const taken = context.row(place)?.exercise.data.removed_sets ?? {};
  if (!taken[type]?.includes(set_index)) return {};
  const left = Object.entries({ ...taken, [type]: taken[type].filter((at) => at !== set_index) });
  const kept = left.filter(([, indexes]) => indexes.length > 0);
  return { removed_sets: orNull(Object.fromEntries(kept)) };
}

/**
 * Logs a set at its place, or overwrites the one logged there. The exercise joins the workout with
 * its first set and is no longer skipped; a paused workout goes on. Sending the same values again
 * changes nothing.
 */
export async function logSet(
  context: ChangeContext,
  place: SetPlace,
  values: LoggedValues,
): Promise<void> {
  if (place.type === 'warmup' && typeof values.rir === 'number')
    throw new ApiError(400, 'rir_on_warmup', 'A warm-up set has no RIR');
  const [stored] = setsAt(context, place);
  const exercise = context.exerciseWith(place, { skipped: false, ...putBack(context, place) });
  const had = (stored?.data.cardio ?? null) as CardioMetrics | null;
  const cardio = values.cardio === undefined ? had : correctMetrics(had, values.cardio);
  const logged = storedValues(values);
  const isSame =
    stored !== undefined &&
    sameJson(cardio, had) &&
    Object.entries(logged).every(
      ([field, value]) => stored.data[field as keyof typeof logged] === value,
    );
  const base = {
    workout_exercise_id: exercise.id,
    ...{ type: place.type, set_index: place.set_index, logged_at: context.at },
  };
  const data = ROW_DATA.logged_sets.parse(
    stored === undefined
      ? { ...base, ...logged, cardio }
      : { ...stored.data, ...logged, cardio, modified_at: context.at },
  );
  const id = stored?.id ?? context.deps.newId();
  const moment = stored === undefined ? context.moment() : context.moment(stored.updatedAt);
  const { workout } = context;
  const isPaused = workout.data.completed_at === null && workout.data.paused_at !== null;
  await context.write([
    ...(isPaused ? context.workoutWith(resumeChange(workout.data, context.at)) : []),
    ...exercise.rows,
    ...(isSame ? [] : [liveRow('logged_sets', id, moment, data)]),
  ]);
}

/**
 * Takes a logged set back; the sets after it keep their places. An exercise left with nothing to
 * remember leaves the workout, unless it stands for a swap; one completed early is open again.
 */
export async function unlogSet(context: ChangeContext, place: SetPlace): Promise<void> {
  const row = context.row(place);
  const found = setsAt(context, place);
  if (row === undefined || found.length === 0) return;
  const deleted = found.map((set) =>
    deletedRow('logged_sets', set.id, context.moment(set.updatedAt)),
  );
  const { data, id, updatedAt } = row.exercise;
  if (row.sets.length > found.length) return context.write(deleted);
  const isBare = !data.skipped && data.extra_sets === null && data.removed_sets === null;
  const isSwap = context.sheet(place)?.swapped ?? false;
  if (isBare && !isSwap) {
    const moment = context.moment(updatedAt, ...row.sets.map((set) => set.updatedAt));
    return context.write([...deleted, deletedRow('workout_exercises', id, moment)]);
  }
  await context.write([...deleted, ...context.exerciseWith(place, { completed_at: null }).rows]);
}

/**
 * Sees to it that the exercise has a set of the kind at `set_index`: in the plan of a free workout,
 * else on top of the plan of the day.
 */
export async function addSet(context: ChangeContext, place: SetPlace): Promise<void> {
  const sheet = requireSheet(context, place);
  const { type, set_index: index } = place;
  const missing = index + 1 - setPlacesOf(sheet, type);
  if (missing <= 0) return;
  if (index >= MAX_SETS) throw new ApiError(400, 'too_many_sets', 'That is too many sets');
  const slot = ownSlot(context, place);
  if (slot !== null) {
    const more = Array.from({ length: missing });
    return context.write(
      changeSlot(context, slotIdOf(slot), (own) =>
        more.reduce<JsonRecord>((changed) => withAddedSet(changed, type), own),
      ),
    );
  }
  const extra = index + 1 - plannedCountOf(sheet, type);
  const extraSets = { ...sheet.extraSets, [type]: Math.max(extra, sheet.extraSets[type] ?? 0) };
  await context.write(context.exerciseWith(place, { extra_sets: extraSets }).rows);
}

/** The plan of a free workout with the last sets of a kind dropped from a slot. */
const withoutLast = (context: ChangeContext, slot: JsonRecord, type: string, count: number) =>
  count === 0
    ? []
    : changeSlot(context, slotIdOf(slot), (own) =>
        Array.from({ length: count }).reduce<JsonRecord>(
          (changed) => withoutLastSet(changed, type),
          own,
        ),
      );

/**
 * What the exercise remembers of a set taken out: that its place is empty, or one set less on top
 * of the plan when it was the last. A free workout's own plan gets shorter instead (`dropped`).
 */
function marksAfter(context: ChangeContext, place: SetPlace, isOwn: boolean) {
  const sheet = requireSheet(context, place);
  const { type, set_index: index } = place;
  const base = plannedCountOf(sheet, type);
  const count = setPlacesOf(sheet, type);
  const removal = removeSetAt({
    ...{ index, count, floor: isOwn ? 0 : base },
    removed: sheet.removedSets[type] ?? [],
  });
  const removed = without(context.row(place)?.exercise.data.removed_sets ?? null, type);
  const removed_sets = orNull(
    removal.removed.length === 0 ? removed : { ...removed, [type]: removal.removed },
  );
  if (isOwn) return { dropped: removal.dropped, marks: { removed_sets } };
  const left = Math.max(0, count - removal.dropped - base);
  const extra = Math.min(sheet.extraSets[type] ?? 0, left);
  const others = without({ ...sheet.extraSets }, type);
  const extra_sets = orNull(extra > 0 ? { ...others, [type]: extra } : others);
  return { dropped: 0, marks: { removed_sets, extra_sets } };
}

/**
 * Takes a set out of this workout with what was logged of it (the app's `removeSetFromWorkout`).
 * The program, the routine and later workouts keep it.
 */
export async function removeSet(context: ChangeContext, place: SetPlace): Promise<void> {
  const sheet = requireSheet(context, place);
  const line = sheet.lines.find(
    (each) => each.type === place.type && each.index === place.set_index,
  );
  if (line === undefined) return;
  if (!canRemoveLine(sheet, line))
    throw new ApiError(409, 'last_set', 'The last set stays: skip or remove the exercise instead');
  const slot = ownSlot(context, place);
  const { dropped, marks } = marksAfter(context, place, slot !== null);
  const row = context.row(place);
  const found = setsAt(context, place);
  const isEmptied = row !== undefined && row.sets.length > 0 && row.sets.length === found.length;
  const isPlain = row === undefined && Object.values(marks).every((value) => value === null);
  const change = isEmptied ? { ...marks, completed_at: null } : marks;
  await context.write([
    ...(slot === null ? [] : withoutLast(context, slot, place.type, dropped)),
    ...found.map((set) => deletedRow('logged_sets', set.id, context.moment(set.updatedAt))),
    ...(isPlain ? [] : context.exerciseWith(place, change).rows),
  ]);
}

/** Writes down the rest taken after a set, if the set is still there. */
export async function restTaken(
  context: ChangeContext,
  place: SetPlace,
  seconds: number,
): Promise<void> {
  const [set] = setsAt(context, place);
  if (set === undefined || set.data.rest_seconds_actual === seconds) return;
  const data = { ...set.data, rest_seconds_actual: seconds };
  await context.write([liveRow('logged_sets', set.id, context.moment(set.updatedAt), data)]);
}
