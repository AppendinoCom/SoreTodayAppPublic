import type { UserTransaction } from '../../../db/user-scope.js';
import type { ChoiceScale } from '../../../engine/bands/choice-scale.js';
import { slotScale } from '../../../engine/bands/gym-bands.js';
import { guideOf } from '../../../engine/cardio/guide.js';
import type { GymHere } from '../../../engine/loads/gym-loads.js';
import type { JsonRecord } from '../../../engine/plan/program-day.js';
import { TIP_SETTINGS, tipSettingsOf } from '../../../engine/tips/tip-settings.js';
import { detectBarKind, isBodyweight } from '../../../engine/workout/exercise-load.js';
import { percentMaxIdOf, plannedLoadOf } from '../../../engine/workout/percent-sheet.js';
import { previousValueOf } from '../../../engine/workout/previous-values.js';
import { canRemoveLine } from '../../../engine/workout/set-removal.js';
import { sheetPlace } from '../../../engine/workout/sheet-order.js';
import {
  sheetKey,
  sheetProgress,
  type DoneExercise,
  type DoneSet,
  type SheetExercise,
  type SheetLine,
} from '../../../engine/workout/sheet-types.js';
import { buildWorkoutSheets } from '../../../engine/workout/sheet.js';
import { cardioEaseChangeOf } from '../../../engine/wellness/cardio-ease-change.js';
import type { DecodedRow } from '../../../model/decode.js';
import type { ExerciseNoteResource } from '../../../model/exercise-note.js';
import { flat } from '../../../model/resources.js';
import type { WorkoutTree } from '../workouts.repository.js';
import { lastingReachOf, type LastingReach, type PlanSources } from './lasting.js';
import { pastOf, type Past } from './live-past.js';
import { percentsOf, type ExercisePercents } from './live-percents.js';
import { workoutTipsOf, type ExerciseTips, type TipsDeps } from './live-tips.js';
import type { LiveWorkoutRepository } from './live.repository.js';
import type { LiveExercise, LiveWorkout, SetValues } from './live.schemas.js';

/** The workout in progress laid out as the app lays it out: exercises, sets, last time's values. */

/** What the sheet says about an exercise besides its sets. */
export interface ExerciseFacts {
  name: string;
  equipment: string[];
  primary_muscles: string[];
  input_mode: string | null;
}

/** What a workout is trained by: its own plan or its program day. */
export interface TrainedPlan {
  slots: JsonRecord[];
  name: string | null;
  program_name: string | null;
  note: string | null;
  effort: 'on' | 'off' | null;
  techniques: { id: string; name: string; description: string | null }[];
  progression: unknown;
  program: JsonRecord | null;
}

export interface SheetDeps extends TipsDeps {
  live: LiveWorkoutRepository;
  /** The lifter's settings as stored, by name; one never set is left out. */
  settings(trx: UserTransaction, names: readonly string[]): Promise<ReadonlyMap<string, unknown>>;
  facts(trx: UserTransaction, ids: readonly string[]): Promise<Map<string, ExerciseFacts>>;
  workoutPlan(trx: UserTransaction, workout: DecodedRow<'workouts'>): Promise<TrainedPlan>;
  /** The gym trained at now, with its weights and bands as it stores them. */
  activeGym(trx: UserTransaction): Promise<GymHere | null>;
  /** The lifter's notes on these exercises, in their order. */
  notesOn(
    trx: UserTransaction,
    exerciseIds: readonly string[],
  ): Promise<Map<string, ExerciseNoteResource[]>>;
}

/** A set of a workout with the row it is stored in. */
export interface StoredSet extends DoneSet {
  row: DecodedRow<'logged_sets'>;
}

const doneSet = (row: DecodedRow<'logged_sets'>): StoredSet => ({
  row,
  type: row.data.type,
  index: row.data.set_index,
  weight: row.data.weight,
  weightText: row.data.weight_text,
  reps: row.data.reps,
  seconds: row.data.seconds,
  meters: row.data.meters,
  rir: row.data.rir,
  loggedAt: row.data.logged_at,
  modifiedAt: row.data.modified_at,
});

const doneExercise = ({
  exercise: { data },
  sets,
}: WorkoutTree['exercises'][number]): DoneExercise<StoredSet> => ({
  exerciseId: data.exercise_id,
  slotId: data.slot_id,
  skipped: data.skipped,
  completedAt: data.completed_at,
  extraSets: data.extra_sets,
  removedSets: data.removed_sets,
  sets: sets.map(doneSet),
});

const isFree = (workout: DecodedRow<'workouts'>) => workout.data.program_id === null;

/** The exercises of a workout lined up against `plan`. */
export function sheetsOf(tree: WorkoutTree, plan: Pick<TrainedPlan, 'slots'>) {
  const order = tree.workout.data.exercise_order;
  return buildWorkoutSheets(plan.slots, tree.exercises.map(doneExercise), order);
}

/** The exercises of a workout as they were trained: in the plan's order or the lifter's own. */
export function inSheetOrder(tree: WorkoutTree, slots: TrainedPlan['slots']): WorkoutTree {
  const places = sheetsOf(tree, { slots }).map(sheetKey);
  const placeOf = ({ exercise: { data } }: WorkoutTree['exercises'][number]) =>
    places.indexOf(sheetKey({ exerciseId: data.exercise_id, slotId: data.slot_id }));
  return { ...tree, exercises: tree.exercises.toSorted((a, b) => placeOf(a) - placeOf(b)) };
}

const NO_VALUES = { weightText: null, meters: null, rir: null };

const valuesOf = (
  set: Omit<DoneSet, 'type' | 'index' | 'loggedAt' | 'modifiedAt'> | null | undefined,
): SetValues | null =>
  set === null || set === undefined
    ? null
    : {
        weight: set.weight,
        weight_text: set.weightText,
        reps: set.reps,
        seconds: set.seconds,
        meters: set.meters,
        rir: set.rir,
      };

/** What the empty fields of a set start from: what the plan itself gives, else the best earlier. */
function startOf(
  line: SheetLine,
  past: Past,
  percents: ExercisePercents | null,
  byText: boolean,
): SetValues | null {
  const earlier = previousValueOf(past.counted, line, { byText });
  const planned = percents === null ? null : plannedLoadOf(line, percents, earlier);
  return valuesOf(planned === null ? earlier : { ...NO_VALUES, ...planned });
}

/** The input mode of an exercise in the workout: the slot's, or how an added one is measured. */
const inputModeOf = (
  sheet: SheetExercise,
  facts: ExerciseFacts | undefined,
  scale: ChoiceScale | null,
): string => {
  if (scale !== null) return 'choice';
  const input = sheet.slot?.['input'];
  if (typeof input === 'string') return input;
  if (sheet.slot === null && facts?.input_mode === 'distance') return 'distance';
  return 'numeric';
};

const exerciseOf = (slot: JsonRecord): string =>
  typeof slot['exercise'] === 'string' ? slot['exercise'] : '';

/** The named technique of a slot's last sets, as the program explains it. */
function techniqueOf(slot: JsonRecord | null, { techniques }: TrainedPlan) {
  const named = slot && techniques.find(({ id }) => id === slot['technique']);
  return named ? { name: named.name, description: named.description } : null;
}

interface ViewOf {
  facts: ExerciseFacts | undefined;
  inputMode: string;
  choices: LiveExercise['choices'];
  technique: LiveExercise['technique'];
  past: Past;
  tips: ExerciseTips;
  percents: ExercisePercents | null;
  free: boolean;
  lasting: LastingReach | null;
  notes: ExerciseNoteResource[];
}

/** What today's sets are held against, and since when earlier ones count. */
const againstPast = ({ bestWeight, resetAt, weekBefore: before, lastTime }: Past) => ({
  last_time: lastTime,
  best_weight: bestWeight,
  counts_from: resetAt,
  week_before: before && {
    ...{ week: before.week, weight: before.weight, this_week: before.thisWeek },
  },
});

function exerciseView(
  sheet: SheetExercise<StoredSet>,
  { facts, inputMode, choices, technique, past, tips, percents, free, lasting, notes }: ViewOf,
): LiveExercise {
  const byText = inputMode === 'text' || inputMode === 'choice';
  const at = (set: DoneSet, line: { type: string; index: number }) =>
    set.type === line.type && set.index === line.index;
  return {
    key: sheetKey(sheet),
    place: sheetPlace(sheet),
    exercise_id: sheet.exerciseId,
    slot_id: sheet.slotId,
    slot: sheet.slot as LiveExercise['slot'],
    name: facts?.name ?? null,
    equipment: facts?.equipment ?? [],
    primary_muscles: facts?.primary_muscles ?? [],
    input_mode: inputMode,
    choices,
    technique,
    bodyweight: isBodyweight(facts?.equipment ?? []),
    bar: facts === undefined ? null : detectBarKind(facts.name, facts.equipment),
    skipped: sheet.skipped,
    completed_at: sheet.completedAt,
    swapped: sheet.swapped,
    removable: sheet.slot !== null || (!free && sheet.slotId === null),
    lasting,
    ...againstPast(past),
    notes,
    extra_sets: { ...sheet.extraSets },
    removed_sets: Object.fromEntries(
      Object.entries(sheet.removedSets).map(([type, indexes]) => [type, [...indexes]]),
    ),
    ...tips.about,
    percent_load: percents?.view ?? null,
    guide: guideOf(sheet.lines.filter((line) => !line.extra).map((line) => line.planned)),
    lines: sheet.lines.map((line) => ({
      type: line.type,
      set_index: line.index,
      extra: line.extra,
      removable: canRemoveLine(sheet, line),
      planned: line.planned,
      logged: line.logged === null ? null : flat(line.logged.row),
      previous: valuesOf(past.last.find((set) => at(set, line))),
      suggested: startOf(line, past, percents, byText),
      tip: tips.of(line),
    })),
  };
}

/** How the workout was eased for the day's Readiness. */
function readinessOf(
  { readiness }: DecodedRow<'workouts'>['data'],
  sheets: readonly SheetExercise[],
): LiveWorkout['readiness'] {
  if (readiness === null) return null;
  const { level, score, removed, patched, cardio } = readiness;
  const isEmpty = (part: object | undefined) => Object.keys(part ?? {}).length === 0;
  const cardioOnly = !isEmpty(cardio) && isEmpty(removed) && isEmpty(patched);
  const slots = sheets.flatMap(({ slot }) => (slot === null ? [] : [slot]));
  const change = cardioEaseChangeOf(cardio, slots);
  return {
    ...{ level, score: score ?? null, cardio_only: cardioOnly },
    cardio_change: change && {
      ...{ intervals: change.intervals, zone: change.zone },
      ...{ seconds_before: change.secondsBefore, seconds_after: change.secondsAfter },
    },
  };
}

/** The whole workout for the screen it is trained on. */
export async function liveWorkoutOf(
  deps: SheetDeps & PlanSources,
  trx: UserTransaction,
  tree: WorkoutTree,
  isManaged: boolean,
): Promise<LiveWorkout> {
  const { id, data } = tree.workout;
  const plan = await deps.workoutPlan(trx, tree.workout);
  const sheets = sheetsOf(tree, plan);
  const ids = [...new Set(sheets.map((sheet) => sheet.exerciseId))];
  const maxIds = sheets.flatMap((sheet) => percentMaxIdOf(sheet) ?? []);
  const named = new Set([...ids, ...maxIds, ...plan.slots.map(exerciseOf)]);
  const facts = await deps.facts(trx, [...named]);
  const gym = await deps.activeGym(trx);
  const notes = await deps.notesOn(trx, ids);
  const past = await pastOf(deps.live, trx, tree.workout, [...new Set([...ids, ...maxIds])]);
  const settings = tipSettingsOf(await deps.settings(trx, TIP_SETTINGS));
  const tips = await workoutTipsOf(deps, trx, { workout: tree.workout, plan, gym, settings });
  const reach = await lastingReachOf(deps, trx, tree.workout, isManaged);
  const free = isFree(tree.workout);
  const { done, total } = sheetProgress(sheets);
  const { program_id, week_number, day_id, routine_id } = data;
  const { started_at, completed_at, paused_at, paused_seconds, note } = data;
  return {
    ...{ id, program_id, week_number, day_id, routine_id },
    ...{ started_at, completed_at, paused_at, paused_seconds, note },
    name: data.name ?? plan.name,
    program_name: plan.program_name,
    plan_note: plan.note,
    is_free: free,
    effort: plan.effort,
    readiness: readinessOf(data, sheets),
    done_sets: done,
    total_sets: total,
    exercises: sheets.map((sheet) => {
      const own = facts.get(sheet.exerciseId);
      const planned = sheet.slot && facts.get(exerciseOf(sheet.slot));
      const scale = sheet.slot && slotScale(sheet.slot, planned ?? undefined, gym?.weights);
      const inputMode = inputModeOf(sheet, own, scale);
      const before = past(sheet);
      const exercise = own ?? null;
      const percents = percentsOf({
        ...{ sheet, exercise, inputMode, settings, gym, pastOf: past },
        nameOf: (exerciseId) => facts.get(exerciseId)?.name ?? null,
        at: new Date(started_at),
      });
      const max = percents?.max ?? null;
      return exerciseView(sheet, {
        ...{ facts: own, inputMode, free, past: before, percents },
        choices: scale?.values ?? null,
        technique: techniqueOf(sheet.slot, plan),
        tips: tips({ sheet, exercise, inputMode, scale, past: before, max }),
        lasting: reach(sheet.slot),
        notes: notes.get(sheet.exerciseId) ?? [],
      });
    }),
  };
}
