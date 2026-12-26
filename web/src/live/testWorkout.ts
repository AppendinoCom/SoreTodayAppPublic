import type { LiveExercise, LiveSet, LiveWorkout, SetValues } from '../api/types';

/** Workouts for the tests, as the server lays them out. */

const NO_VALUES: SetValues = {
  ...{ weight: null, weight_text: null, reps: null },
  ...{ seconds: null, meters: null, rir: null },
};

export const values = (some: Partial<SetValues>): SetValues => ({ ...NO_VALUES, ...some });

const AT = '2026-12-22T09:00:00.000Z';

/** What the server suggests for a set; its reason and values as given. */
export const tipOf = (some: Partial<NonNullable<LiveSet['tip']>>): NonNullable<LiveSet['tip']> => ({
  ...{ reason: 'aimHigher', trend: 'steady', weight: null, weight_text: null, seconds: null },
  ...{ reps_min: null, reps_max: null, or_more: false, rir: null, factor: null },
  ...{ base_weight: null, base_weight_text: null, base_reps: null, values: NO_VALUES },
  ...{ percent: null, one_rep_max: null },
  ...some,
});

export const loggedAs = (
  type: string,
  index: number,
  some: Partial<SetValues> = { reps: 8 },
): NonNullable<LiveSet['logged']> =>
  ({
    ...{ id: `${type}${index}`, type, set_index: index, logged_at: AT },
    ...{ rest_seconds_actual: null, modified_at: null, cardio: null },
    ...values(some),
  }) as NonNullable<LiveSet['logged']>;

export const line = (type: string, index: number, more: Partial<LiveSet> = {}): LiveSet =>
  ({
    ...{ type, set_index: index, extra: false, removable: true },
    ...{ planned: null, logged: null, previous: null, suggested: null, tip: null },
    ...more,
  }) as LiveSet;

export const exercise = (
  name: string,
  lines: LiveSet[],
  more: Partial<LiveExercise> = {},
): LiveExercise => {
  const slotId = more.slot_id === undefined ? `slot-${name}` : more.slot_id;
  return {
    ...{ key: `${slotId ?? ''}/${name}`, place: slotId ?? `/${name}`, exercise_id: name },
    ...{ slot_id: slotId, slot: slotId === null ? null : { id: slotId, exercise: name } },
    ...{ name, equipment: [], primary_muscles: [], input_mode: 'numeric', bodyweight: false },
    ...{ choices: null, technique: null },
    ...{ bar: null, skipped: false, completed_at: null, swapped: false, removable: true },
    ...{ lasting: null, best_weight: null, notes: [], extra_sets: {}, removed_sets: {} },
    ...{ easy_week: null, effort_limit: null, break_days: null, progression: null },
    ...{ guide: null, percent_load: null, counts_from: null, week_before: null, lines },
    ...more,
  };
};

export const workout = (
  exercises: LiveExercise[],
  more: Partial<LiveWorkout> = {},
): LiveWorkout => ({
  ...{ id: 'w1', name: 'Push', program_name: null, program_id: null, week_number: null },
  ...{ day_id: null, routine_id: null, started_at: AT, completed_at: null, paused_at: null },
  ...{ paused_seconds: 0, note: null, plan_note: null, is_free: true, effort: null },
  ...{ readiness: null, done_sets: 0, total_sets: 0, exercises },
  ...more,
});

/** A storage of the browser that lives as long as the test. */
export function memoryStorage(): Storage {
  const items = new Map<string, string>();
  return {
    get length() {
      return items.size;
    },
    key: (at) => [...items.keys()][at] ?? null,
    getItem: (key) => items.get(key) ?? null,
    setItem: (key, value) => void items.set(key, value),
    removeItem: (key) => void items.delete(key),
    clear: () => items.clear(),
  };
}
