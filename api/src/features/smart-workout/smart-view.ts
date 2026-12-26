import {
  changesAnything,
  MUCH_LIGHTER_FROM,
  type AheadAdjustment,
} from '../../engine/generator/ahead.js';
import { estimatedMinutes, setsCut, uncutMinutes } from '../../engine/generator/edits.js';
import { workingSetsOf } from '../../engine/generator/readiness.js';
import { sessionTitle } from '../../engine/generator/smart-names.js';
import { SMART_MINUTES } from '../../engine/generator/smart-settings.js';
import type { SmartLift, SmartWorkout } from '../../engine/generator/smart.js';
import type { DoneCardio } from '../../engine/generator/today.js';
import { isRecord } from '../../engine/plan/program-day.js';
import { plannedSetsOf } from '../../engine/plan/planned-sets.js';
import type { LogWorkout } from '../../engine/stats/log.js';
import { workoutTotals } from '../../engine/stats/workout-totals.js';
import { isFixed, type PlanItem } from '../../engine/week-planner/item.js';
import type { SmartFacts } from './smart-facts.js';
import { planOf, type PlanFrame } from './smart-plan.js';
import type { AskedWorkout } from './smart-request.js';
import type {
  AheadKind,
  SmartProposalJson,
  SmartWish,
  SmartWorkoutJson,
} from './smart-workout.schemas.js';

/** The proposal as the client shows it. */

type LiftView = SmartWorkoutJson['lifts'][number];
type DoneView = SmartProposalJson['advice']['done_today'][number];
type PlannedView = SmartProposalJson['ahead']['planned'][number];

const textOrNull = (value: unknown): string | null => (typeof value === 'string' ? value : null);
const numberOrNull = (value: unknown): number | null => (typeof value === 'number' ? value : null);

function liftView(facts: SmartFacts, workout: SmartWorkout, lift: SmartLift): LiftView {
  const { slot, exercise, muscle, load } = lift;
  const working = workingSetsOf(slot);
  const [first] = working;
  return {
    ...{ slot_id: slot.id, exercise_id: exercise.id, name: exercise.name, muscle },
    movement_id: facts.exercises.get(exercise.id)?.movement_id ?? null,
    thumbnail_url: facts.exercises.get(exercise.id)?.thumbnail_url ?? null,
    equipment: [...exercise.equipment],
    superset: textOrNull(slot['superset']),
    work_sets: working.length,
    work_sets_before: working.length + setsCut(workout, lift),
    warmup_sets: plannedSetsOf(slot).filter(({ type }) => type === 'warmup').length,
    reps: textOrNull(first?.['reps']),
    rir: numberOrNull(first?.['rir']),
    rest_seconds: numberOrNull(first?.['rest']),
    load:
      load === null
        ? null
        : { kilograms: load.kilograms, source: load.source, is_held: load.isHeld },
  };
}

function cardioView(facts: SmartFacts, workout: SmartWorkout): SmartWorkoutJson['cardio'] {
  const { conditioning, readiness } = workout;
  if (conditioning === null) return null;
  const { placement, minutes, slot, modality } = conditioning;
  const before = readiness.blockBefore;
  const exerciseId = textOrNull(slot['exercise']) ?? '';
  return {
    ...{ placement, minutes, exercise_id: exerciseId },
    name: facts.exercises.get(exerciseId)?.name ?? modality,
    before: before === null ? null : { placement: before.placement, minutes: before.minutes },
  };
}

const sum = (values: readonly number[]): number => values.reduce((a, b) => a + b, 0);

export function workoutView(
  facts: SmartFacts,
  workout: SmartWorkout,
  frame: PlanFrame,
): SmartWorkoutJson {
  const lifts = workout.lifts.map((lift) => liftView(facts, workout, lift));
  const { target } = workout;
  return {
    plan: planOf(workout, frame),
    title: sessionTitle(
      target.focus,
      target.muscles.map(({ muscle }) => muscle),
    ),
    lifts,
    cardio: cardioView(facts, workout),
    work_sets: sum(lifts.map(({ work_sets: sets }) => sets)),
    work_sets_before: sum(lifts.map(({ work_sets_before: sets }) => sets)),
    estimated_minutes: estimatedMinutes(workout),
    estimated_minutes_before: uncutMinutes(workout),
  };
}

export const plannedView = ({ id, day, kind, document }: PlanItem): PlannedView => ({
  ...{ id, day, kind, document },
});

const minutesOf = (seconds: number): number => Math.round(seconds / 60);
/** Its own name, else its plan's; a program's day has neither. */
const nameOf = ({ name, plan }: LogWorkout): string | null =>
  [name, isRecord(plan) ? textOrNull(plan['name']) : null].find((each) => each?.trim()) ?? null;
const lengthOf = (workout: LogWorkout): number =>
  workoutTotals(workout.startedAt, workout.completedAt, [], workout).durationSeconds ?? 0;

const cardioDone = (facts: SmartFacts, done: DoneCardio): DoneView => ({
  ...{ workout_id: done.workoutId, kind: 'cardio', modality: done.modality, meters: done.meters },
  name: facts.workouts.find(({ id }) => id === done.workoutId)?.name ?? null,
  minutes: minutesOf(done.seconds),
  covers_day: done.coversCardio,
});

/** The finished lifting and the cardio of today that is a session, first to last. */
export function doneToday(facts: SmartFacts): DoneView[] {
  const { training, workouts } = facts;
  const lifted = new Set(training.liftedIds);
  return [
    ...workouts
      .filter(({ id }) => lifted.has(id))
      .map((workout): DoneView => ({
        ...{ workout_id: workout.id, kind: 'lifting', name: nameOf(workout), modality: null },
        ...{ meters: 0, minutes: minutesOf(lengthOf(workout)), covers_day: true },
      })),
    ...training.cardio.filter(({ isSession }) => isSession).map((done) => cardioDone(facts, done)),
  ];
}

/** Which of the app's reasons it is, the strongest first. */
function aheadKind(ahead: AheadAdjustment): AheadKind | null {
  if (!changesAnything(ahead)) return null;
  const { because, today, race, spared } = ahead;
  if (race !== null && because === null && today === null) return 'taper';
  if (today !== null) {
    if (spared === null) return 'noCardio';
    return spared === 'legs' ? 'lighterLegs' : 'lighterUpper';
  }
  if (because === null) return null;
  if (ahead.harder) return 'harder';
  if (spared === 'upper') return 'lighterUpper';
  const isLittle = because.kind === 'strength' && ahead.legs < MUCH_LIGHTER_FROM;
  return spared === 'legs' && isLittle ? 'easyCardio' : 'lighterLegs';
}

function aheadView(facts: SmartFacts, { day }: AskedWorkout): SmartProposalJson['ahead'] {
  const { ahead, plans } = day;
  const kind = aheadKind(ahead);
  const planned = kind === 'taper' ? ahead.race : ahead.because;
  return {
    change:
      kind === null
        ? null
        : {
            kind,
            planned: ahead.today !== null || planned === null ? null : plannedView(planned),
            done: ahead.today === null ? null : cardioDone(facts, ahead.today),
          },
    planned: plans.filter(isFixed).map(plannedView),
  };
}

function targetsView({ target }: SmartWorkout): SmartProposalJson['targets'] {
  return target.muscles.map(({ muscle, freshness, weeklySets, weeklyTarget }) => ({
    ...{ muscle, percent: Math.round(freshness * 100) },
    ...{ weekly_sets: Math.round(weeklySets), weekly_target: weeklyTarget },
  }));
}

export function proposalView(
  facts: SmartFacts,
  asked: AskedWorkout,
  wish: SmartWish,
  workout: SmartWorkout | null,
): SmartProposalJson {
  const { advice, settings, isAccepted, today } = facts;
  const { request, day, gym } = asked;
  const { choice, profile } = request;
  const frame = { day: day.day, gymId: gym?.id ?? null, goal: profile.goal, level: profile.level };
  return {
    today,
    advice: {
      ...{ day: advice.day, reason: advice.reason, workout_id: advice.continueId },
      planned: advice.planned === null ? null : plannedView(advice.planned),
      done_today: doneToday(facts),
      from_week_plan: isAccepted,
    },
    ...{ goal: profile.goal, has_profile: settings.hasProfile },
    gym: gym === null ? null : { id: gym.id, name: gym.name },
    ...{ minutes: request.minutes, minutes_choices: [...SMART_MINUTES] },
    focus: choice.kind === 'focus' ? choice.focus : null,
    muscles: choice.kind === 'muscles' ? [...choice.muscles] : [],
    ...{ again_today: day.againToday, plan_as_usual: wish.plan_as_usual === true },
    targets: workout === null ? [] : targetsView(workout),
    ahead: aheadView(facts, asked),
    workout: workout === null ? null : workoutView(facts, workout, frame),
  };
}
