/**
 * The kinds of rows a lifter's devices keep in step with the server, parents before children: a
 * batch is applied in this order, so a new workout is there before its exercises and their sets.
 */
export const COLLECTIONS = [
  'exercises',
  'gyms',
  'settings',
  'programs',
  'program_runs',
  'slot_changes',
  'routine_folders',
  'routines',
  'workouts',
  'workout_exercises',
  'logged_sets',
  'exercise_notes',
  'progress_resets',
  'week_plan_days',
  'day_moves',
  'planned_sessions',
  'day_notes',
  'body_weights',
  'body_measurements',
  'wellness_days',
  'wellness_check_ins',
] as const;

export type Collection = (typeof COLLECTIONS)[number];

/** Where a row hangs: the collection of its parent and the field that holds the parent's id. */
export interface ParentLink {
  collection: Collection;
  /** A field of the row's data, or `id` when the row shares its parent's id. */
  ref: string;
}

/** A row without its parent is not shown; deleting the parent takes the row with it. */
export const PARENTS: Readonly<Partial<Record<Collection, ParentLink>>> = {
  program_runs: { collection: 'programs', ref: 'id' },
  slot_changes: { collection: 'programs', ref: 'program_id' },
  workout_exercises: { collection: 'workouts', ref: 'workout_id' },
  logged_sets: { collection: 'workout_exercises', ref: 'workout_exercise_id' },
};

/** The plan of a lifter managed by a coach: they can only read it, the coach writes it. */
export const COACHED_PLAN: ReadonlySet<Collection> = new Set<Collection>([
  'programs',
  'slot_changes',
  'routine_folders',
  'routines',
  'week_plan_days',
  'day_moves',
  'planned_sessions',
]);

const ORDER: ReadonlyMap<string, number> = new Map(
  COLLECTIONS.map((collection, index) => [collection, index]),
);

/** Place of a collection in {@link COLLECTIONS}. */
export function orderOf(collection: Collection): number {
  return ORDER.get(collection) ?? COLLECTIONS.length;
}

/** The collections hanging directly under `collection`. */
export function childrenOf(collection: Collection): Collection[] {
  return COLLECTIONS.filter((child) => PARENTS[child]?.collection === collection);
}

/**
 * Every line of descent below `collection`, nearest first: for `workouts` that is
 * `[workout_exercises]` and `[workout_exercises, logged_sets]`.
 */
export function descentsOf(collection: Collection): Collection[][] {
  return childrenOf(collection).flatMap((child) => [
    [child],
    ...descentsOf(child).map((rest) => [child, ...rest]),
  ]);
}
