import fixture from '../../../fixtures/smart-workout.json' with { type: 'json' };
import { localDay, UTC_CALENDAR } from '../engine/calendar/lifter-calendar.js';
import { cardioActivities } from '../engine/cardio/log.js';
import { prefsOf, type TrainingGoal } from '../engine/cardio/prefs.js';
import { adaptedDay } from '../engine/generator/adapted-day.js';
import {
  aheadOf,
  beforeRace,
  spentToday,
  withToday,
  type AheadAdjustment,
} from '../engine/generator/ahead.js';
import type { Preference, Variety } from '../engine/generator/appeal.js';
import {
  planConditioning,
  type BlockChoice,
  type ConditioningBlock,
} from '../engine/generator/conditioning.js';
import * as edits from '../engine/generator/edits.js';
import { infoOfLift, type LiftExercise } from '../engine/generator/lift-exercise.js';
import type { PastSet, PastWorkout } from '../engine/generator/past.js';
import type { Level } from '../engine/generator/prescription.js';
import { AS_PLANNED, workingSetsOf } from '../engine/generator/readiness.js';
import type { SessionChoice } from '../engine/generator/session-target.js';
import {
  coachOf,
  loadInputOf,
  smartWorkout,
  type SmartRequest,
  type SmartWorkout,
} from '../engine/generator/smart.js';
import { smartStart } from '../engine/generator/start.js';
import { todayTraining } from '../engine/generator/today.js';
import type { GymHere } from '../engine/loads/gym-loads.js';
import { readGymWeights } from '../engine/loads/gym-weights-of.js';
import type { WeightUnit } from '../engine/loads/lifter-unit.js';
import { DEFAULT_PLATES } from '../engine/loads/plate-loading.js';
import type { JsonRecord } from '../engine/plan/program-day.js';
import { freshnessFrom, muscleRecovery } from '../engine/stats/recovery.js';
import { gridOf } from '../engine/tips/sheet-tips.js';
import type { ReadinessEase } from '../engine/tips/tip.js';
import { plannerProfile } from '../engine/week-planner/candidates.js';
import type { Focus, PlanItem } from '../engine/week-planner/item.js';
import type { ExerciseLibrary } from '../library/exercise-library.js';

/** Working out the cases of `fixtures/smart-workout.json` with the API's generator. */

interface CaseSet extends Partial<PastSet> {
  /** How many alike sets this stands for. */
  x?: number;
  text?: string;
}
interface CaseWorkout {
  at: string;
  lighter?: boolean;
  exercises: Record<string, CaseSet[]>;
}
interface Edit {
  remove?: number;
  move?: number;
  to?: number;
  sets?: number;
  of?: number;
  replace?: number;
  with?: string;
  add?: string;
  cardio?: BlockChoice;
}
export interface SmartCase {
  name: string;
  now?: string;
  log: string;
  gym: string | null;
  minutes: number;
  profile: { goal: TrainingGoal; level: Level; prescribeRir?: boolean; variety?: Variety };
  seed: number;
  unit?: WeightUnit;
  choice?: { focus?: Focus; muscles?: string[] };
  marks?: Record<string, Preference>;
  cardio?: unknown;
  minutes_left?: number;
  planned_minutes?: number;
  plans?: PlanItem[];
  again_today?: boolean;
  readiness?: { level: ReadinessEase; band?: string; score?: number };
  edits?: Edit[];
  expected: unknown;
}
export interface AdaptedCase {
  name: string;
  gym: string;
  trained: string[];
  never: string[];
  slots: JsonRecord[];
  expected: unknown;
}

export const shared = fixture as unknown as {
  now: string;
  gyms: Record<string, GymHere>;
  own: { id: string; name: string; muscles: string[]; equipment: string[]; archived?: boolean }[];
  logs: Record<string, CaseWorkout[]>;
  cases: SmartCase[];
  sweep: SmartCase[];
  adapted: AdaptedCase[];
};

/** The cases tell the lifter's own clock; here it runs in UTC. */
const calendar = UTC_CALENDAR;
const momentOf = (local: string): Date => new Date(`${local}Z`);

export const catalogueOf = (library: ExerciseLibrary): Map<string, LiftExercise> =>
  new Map(
    [
      ...library.all.map((entry) => ({
        ...{ id: entry.id, name: entry.name, equipment: entry.equipment, source: 'library' },
        ...{ primary_muscles: entry.primaryMuscles, secondary_muscles: entry.secondaryMuscles },
        ...{ input_mode: entry.inputMode, library_id: entry.libraryId, is_archived: false },
        substitution_ids: [],
      })),
      ...shared.own.map((own) => ({
        ...{ id: own.id, name: own.name, equipment: own.equipment, source: 'custom' },
        ...{ primary_muscles: own.muscles, secondary_muscles: [], input_mode: null },
        ...{ library_id: null, is_archived: own.archived === true, substitution_ids: [] },
      })),
    ].map((exercise) => [exercise.id, exercise]),
  );

function setsOf(sets: readonly CaseSet[], loggedAt: string): PastSet[] {
  const next = new Map<string, number>();
  return sets
    .flatMap(({ x = 1, ...set }) => Array.from({ length: x }, () => set))
    .map(({ text = null, type = 'working', ...set }) => {
      const index = next.get(type) ?? 0;
      next.set(type, index + 1);
      return {
        ...{ weight: null, reps: null, seconds: null, meters: null, rir: null, cardio: null },
        ...{ ...set, type, index, weightText: text, loggedAt, modifiedAt: null },
      };
    });
}

const logOf = (workouts: readonly CaseWorkout[]): PastWorkout[] =>
  workouts.map(({ at, lighter = false, exercises }, index) => {
    const startedAt = momentOf(at).toISOString();
    return {
      ...{ id: `w${index + 1}`, startedAt, madeLighter: lighter },
      completedAt: new Date(Date.parse(startedAt) + 3_600_000).toISOString(),
      ...{ pausedSeconds: 0, pausedAt: null, name: null, plan: null, position: null },
      exercises: Object.entries(exercises).map(([exerciseId, sets]) => ({
        ...{ exerciseId, slotId: null, sets: setsOf(sets, startedAt) },
      })),
    };
  });

const choiceOf = (choice: SmartCase['choice']): SessionChoice => {
  if (choice?.focus !== undefined) return { kind: 'focus', focus: choice.focus };
  if (choice?.muscles !== undefined) return { kind: 'muscles', muscles: choice.muscles };
  return { kind: 'auto' };
};

const infoIn = (exercises: Map<string, LiftExercise>) => (id: string) => {
  const exercise = exercises.get(id);
  return exercise === undefined ? undefined : infoOfLift(exercise);
};

/** The weights and the plates of the case's gym, in the lifter's unit. */
function loadsAt(gym: GymHere | null, unit: WeightUnit = 'kg') {
  const plates = readGymWeights(gym?.weights).plates ?? DEFAULT_PLATES;
  const settings = {
    ...{ unit, step: 'usual' as const, plates },
    ...{ showsTips: true, showsPlates: true, tracksEffort: true },
  };
  return {
    barWeight: plates.bar,
    gridOf: (exercise: LiftExercise) => gridOf({ exercise, inputMode: 'numeric', settings, gym }),
  };
}

function coachIn(json: SmartCase, workouts: PastWorkout[], infoOf: ReturnType<typeof infoIn>) {
  const log = workouts.flatMap(({ id, startedAt, plan, exercises }) =>
    exercises.map((exercise) => ({ ...exercise, workoutId: id, startedAt, plan })),
  );
  return {
    prefs: prefsOf(json.cardio, json.profile.goal),
    items: json.gym === null ? null : shared.gyms[json.gym]!.equipment,
    history: cardioActivities(log, infoOf),
    minutesLeft: json.minutes_left ?? null,
    plannedMinutes: json.planned_minutes ?? null,
  };
}

/** The request a case stands for, as the API puts one together. */
function requestOf(json: SmartCase, exercises: Map<string, LiftExercise>): SmartRequest {
  const now = momentOf(json.now ?? shared.now);
  const workouts = logOf(shared.logs[json.log]!);
  const gym = json.gym === null ? null : shared.gyms[json.gym]!;
  const { goal, level, prescribeRir = false, variety = 'medium' } = json.profile;
  const infoOf = infoIn(exercises);
  const real = muscleRecovery(workouts, infoOf, now);
  const training = todayTraining({ workouts, infoOf, now, calendar });
  const day = localDay(now, calendar);
  const { plans = [], marks = {}, readiness } = json;
  return {
    ...{ exercises, workouts, now, calendar, gym, minutes: json.minutes, seed: json.seed },
    profile: { goal, level, split: plannerProfile(json.profile).split, withRir: prescribeRir },
    taste: { preferences: new Map(Object.entries(marks)), variety },
    choice: choiceOf(json.choice),
    recovery: json.again_today === true ? spentToday(real, training.trainedMuscles) : real,
    ...loadsAt(gym, json.unit),
    coach: coachIn(json, workouts, infoOf),
    ahead: beforeRace(withToday(aheadOf(plans, day), training.cardio), plans, day),
    readiness: readiness === undefined ? AS_PLANNED : { band: null, score: null, ...readiness },
  };
}

function edited(workout: SmartWorkout, edit: Edit, request: SmartRequest): SmartWorkout {
  const input = loadInputOf(request);
  const lift = (id: string) => request.exercises.get(id)!;
  if (edit.remove !== undefined) return edits.withoutLift(workout, edit.remove);
  if (edit.move !== undefined) return edits.movedLift(workout, edit.move, edit.to!);
  if (edit.sets !== undefined) return edits.withSetCount(workout, edit.of!, edit.sets);
  if (edit.replace !== undefined)
    return edits.replacedLift(workout, edit.replace, lift(edit.with!), input);
  if (edit.add !== undefined) return edits.withAddedLift(workout, lift(edit.add), input);
  const block = planConditioning(coachOf(request), {
    ...{ choice: edit.cardio!, sessionMinutes: request.minutes, focus: null },
    freshnessOf: freshnessFrom(request.recovery),
  });
  return edits.withConditioning(workout, block);
}

const rounded = (value: number): number => Number(value.toFixed(6));
const local = (moment: string | null): string | null => moment?.slice(0, 19) ?? null;

const blockOf = (block: ConditioningBlock | null) =>
  block === null ? null : { minutes: block.minutes, placement: block.placement, slot: block.slot };

const aheadOfCase = (ahead: AheadAdjustment) => ({
  ...{ legs: rounded(ahead.legs), upper: rounded(ahead.upper), cardio: ahead.cardio },
  ...{ harder: ahead.harder, because: ahead.because?.id ?? null, spared: ahead.spared },
  ...{ today: ahead.today?.workoutId ?? null, taper: ahead.taper, race: ahead.race?.id ?? null },
});

/** The whole proposal of a case after its edits, and what it starts as. */
export function smartWorkoutOf(json: SmartCase, exercises: Map<string, LiftExercise>) {
  const request = requestOf(json, exercises);
  const workout = (json.edits ?? []).reduce(
    (made, edit) => edited(made, edit, request),
    smartWorkout(request),
  );
  const { plan, removed, mark } = smartStart(workout, {
    ...{ id: 'x', name: 'Smart' },
    noteOf: ({ load }) => (load === null || load.source === 'progression' ? null : load.source),
  });
  const slots = plan['slots'] as JsonRecord[];
  return {
    focus: workout.target.focus,
    muscles: workout.target.muscles.map((each) => ({
      ...{ muscle: each.muscle, freshness: rounded(each.freshness), weekly_sets: each.weeklySets },
      ...{ weekly_target: each.weeklyTarget, last_trained_at: local(each.lastTrainedAt) },
    })),
    lifts: workout.lifts.map((lift) => ({
      ...{ slot: lift.slot, muscle: lift.muscle, cut: edits.setsCut(workout, lift) },
      load:
        lift.load === null
          ? null
          : {
              kilograms: rounded(lift.load.kilograms),
              ...{ source: lift.load.source, held: lift.load.isHeld },
            },
    })),
    conditioning: blockOf(workout.conditioning),
    ahead: aheadOfCase(workout.ahead),
    minutes: edits.estimatedMinutes(workout),
    uncut_minutes: edits.uncutMinutes(workout),
    starts: {
      order: slots.map(({ id }) => id),
      sets: slots.map((slot) => workingSetsOf(slot).length),
      notes: slots.map(({ note = null }) => note),
      ...{ progression: plan['progression'], removed, mark },
    },
  };
}

/** A proposal in one line a lift. */
export function smartLinesOf(json: SmartCase, exercises: Map<string, LiftExercise>): string[] {
  const workout = smartWorkout(requestOf(json, exercises));
  const { conditioning: block } = workout;
  return [
    ...workout.lifts.map(({ slot, exercise, muscle, load }) =>
      [
        ...[exercise.id, muscle, `${workingSetsOf(slot).length} sets`],
        ...(slot['superset'] === undefined ? [] : [`superset ${String(slot['superset'])}`]),
        ...(load === null ? [] : [`${load.kilograms.toFixed(2)} kg ${load.source}`]),
      ].join(', '),
    ),
    ...(block === null ? [] : [`${block.slot.exercise}, ${block.placement} ${block.minutes} min`]),
    `${workout.target.focus}, ${edits.estimatedMinutes(workout)} min`,
  ];
}

export function adaptedDayOf(json: AdaptedCase, exercises: Map<string, LiftExercise>) {
  const { slots, swaps } = adaptedDay(json.slots, {
    ...{ exercises, gym: shared.gyms[json.gym]! },
    ...{ trained: new Set(json.trained), excluded: new Set(json.never) },
  });
  return {
    slots,
    swaps: swaps.map(({ slotId, original, replacement }) => ({
      ...{ slot: slotId, from: original.id, to: replacement?.id ?? null },
    })),
  };
}
