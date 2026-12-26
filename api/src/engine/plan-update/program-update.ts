import type { SlotChangeRef } from '../plan/program-day.js';
import { sameJson } from '../plan/slot-sets.js';
import { withoutCopiedSets } from './copied-sets.js';
import {
  exerciseRenames,
  refreshedExercises,
  type ExerciseRefresh,
  type ExerciseRename,
  type OtherProgram,
} from './exercise-refresh.js';
import {
  exercisesIn,
  NO_FORMER_EXERCISES,
  type FormerExercises,
  type FormerIds,
  type UpdateExercise,
} from './former-exercises.js';
import {
  changeOfToday,
  formerSlotsOf,
  knownToday,
  pinned,
  withFormerDefaults,
  withIdsOfToday,
  withoutPinsOfSwapped,
} from './former-ids.js';
import { droppedSlots, exercisesNotIn, type OwnExercise } from './own-exercises.js';
import { documentOf, type Plan, type RunPlan } from './plan.js';
import { planChanges, type PlanChange } from './program-changes.js';
import { mergeProgram, TAKE_ALL, type UpdateSelection } from './program-merge.js';

/**
 * What a newer version does to the lifter's copy of a program. `plain`: they never changed the
 * plan, it becomes the new version. `keepsEdits`: they changed it, or have exercises the new
 * version lacks; theirs stays, the rest is new. `losesEdits`: they changed it in a way the new
 * version cannot be laid under, so taking it means losing the edits.
 */
export const PROGRAM_UPDATE_KINDS = ['plain', 'keepsEdits', 'losesEdits'] as const;
export type ProgramUpdateKind = (typeof PROGRAM_UPDATE_KINDS)[number];

/** An update of a stored program, worked out and not yet done. */
export interface ProgramUpdate<S extends SlotChangeRef> {
  kind: ProgramUpdateKind;
  /** The plan after the update. */
  plan: Plan;
  /** The new version as it came, the one a reset goes back to. */
  original: Plan;
  /** What reads differently, with the lifter's swaps on it. */
  changes: PlanChange[];
  /** Whether the two versions can be combined, so the changes can be taken one by one. */
  canChoose: boolean;
  /**
   * The exercises the new version does not have and no earlier one had. They stay, each until the
   * lifter says otherwise; none when the two versions cannot be combined.
   */
  own: OwnExercise[];
  /** The lifter's swaps that still have their slot, following the sets of the new version. */
  swaps: S[];
  /** The exercises that get another name, video, note or other substitutions, or equipment. */
  exercises: ExerciseRefresh[];
  /** The exercises of the plan that go by another name from now on. */
  renames: ExerciseRename[];
  /**
   * Slots of the copy that have another id in the new version. What was logged under the old one
   * belongs to the new.
   */
  formerSlots: FormerIds;
}

export interface UpdateInput<S extends SlotChangeRef> {
  /** The plan now. */
  stored: Plan;
  /** The version it was brought in as; null when that is not known: edited past telling what. */
  original: Plan | null;
  latest: Plan;
  swaps: readonly S[];
  /** The exercises the lifter has. */
  known: ReadonlyMap<string, UpdateExercise>;
  /** What earlier versions said about the exercises. */
  former?: FormerExercises;
  /** The lifter's other programs. */
  others?: readonly OtherProgram[];
  /** The cycle the lifter is in, whose swaps the changes are told with. */
  cycle?: number;
  /** What they do not want of the update. */
  selection?: UpdateSelection;
}

/** What of the update is about today's ids. */
interface Today {
  ids: FormerIds;
  slots: FormerIds;
  known: ReadonlyMap<string, UpdateExercise>;
}

const planToday = (plan: Plan, { ids, known }: Today): Plan =>
  withIdsOfToday(withFormerDefaults(plan, ids, known), ids);

/** The stored run, its plan and its swaps, with the ids of today. */
function runToday<S extends SlotChangeRef>(run: RunPlan<S>, today: Today): RunPlan<S> {
  const plan = planToday(run.plan, today);
  const swaps = run.swaps.map((swap) => changeOfToday(swap, today.slots, today.ids));
  return {
    ...run,
    plan,
    swaps: withoutPinsOfSwapped(swaps, withIdsOfToday(run.plan, today.ids), plan),
  };
}

/** The plan after the update, with the lifter's swaps on the plan before it. */
function runAfter<S extends SlotChangeRef>(
  plan: Plan,
  before: RunPlan<S>,
  base: Plan | null,
  { left }: UpdateSelection,
): RunPlan<S> & { swaps: S[] } {
  const slotIds = new Set(plan.days.flatMap(({ slots }) => slots.map(({ id }) => id)));
  const still = before.swaps.filter(({ slotId }) => slotIds.has(slotId));
  const plans = base === null ? [before.plan] : [before.plan, base];
  const swaps = withoutPinsOfSwapped(withoutCopiedSets(still, plans, left), before.plan, plan);
  return { ...before, plan, swaps };
}

const samePlan = (a: Plan, b: Plan): boolean => sameJson(documentOf(a), documentOf(b));

/**
 * Works out how the latest version of a program gets into the lifter's copy of it (the app's
 * `planProgramUpdate`). The copy keeps its own id: the log and the run are kept under it, also
 * where the app now calls the program otherwise.
 */
export function planProgramUpdate<S extends SlotChangeRef>(
  input: UpdateInput<S>,
): ProgramUpdate<S> {
  const { stored, original, latest, swaps, known, cycle = 1, selection = TAKE_ALL } = input;
  const former = input.former ?? NO_FORMER_EXERCISES;
  const brought = exercisesIn(latest);
  const ids = former.idsBefore(brought.map(({ id }) => id));
  const today: Today = { ids, slots: formerSlotsOf(stored, ids), known: knownToday(known, ids) };
  const before = runToday({ plan: stored, swaps, cycle }, today);
  const base = original && planToday(original, today);
  const exercises = refreshedExercises(latest, known, former, input.others ?? []);
  const after = new Map([
    ...brought.map((exercise) => [exercise.id, exercise] as const),
    ...known,
    ...exercises.map(({ to }) => [to.id, to] as const),
  ]);
  const fresh = { ...pinned({ ...latest, id: stored.id }, after), exercises: [] };
  const dropped: ReadonlySet<string> = base
    ? droppedSlots(fresh, before, base, former.slotsBefore(latest.id))
    : new Set();
  const merged =
    base && mergeProgram({ mine: before.plan, base, theirs: fresh, dropped, selection });
  const run = runAfter(merged ?? fresh, before, base, selection);
  const own = merged ? exercisesNotIn(fresh, before, after, dropped) : [];
  const isUntouched = base !== null && samePlan(before.plan, base) && own.length === 0;
  return {
    kind: isUntouched ? 'plain' : merged ? 'keepsEdits' : 'losesEdits',
    plan: run.plan,
    original: fresh,
    changes: planChanges(before, run, { before: today.known, after }),
    canChoose: merged !== null,
    own,
    swaps: run.swaps,
    exercises,
    renames: exerciseRenames(stored, ids, exercises, { before: known, after }),
    formerSlots: today.slots,
  };
}
