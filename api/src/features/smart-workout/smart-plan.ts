import { NOTHING_AHEAD } from '../../engine/generator/ahead.js';
import type { ConditioningBlock } from '../../engine/generator/conditioning.js';
import type { Level } from '../../engine/generator/prescription.js';
import { prescriptionFor } from '../../engine/generator/prescription.js';
import { AS_PLANNED, type SmartReadiness } from '../../engine/generator/readiness.js';
import type { SmartWorkout } from '../../engine/generator/smart.js';
import type { TrainingGoal } from '../../engine/cardio/prefs.js';
import type { Slot } from '../../engine/generator/slots.js';
import { exerciseOf, type SmartFacts } from './smart-facts.js';
import type { SmartPlanJson } from './smart-workout.schemas.js';

/** A proposed workout as the client holds it, and back. */

export interface PlanFrame {
  day: string;
  gymId: string | null;
  goal: TrainingGoal;
  level: Level;
}

type BlockJson = NonNullable<SmartPlanJson['cardio']>;

const slotJson = (slot: Slot) => slot as SmartPlanJson['lifts'][number]['slot'];
const blockJson = (block: ConditioningBlock | null): BlockJson | null =>
  block === null ? null : { ...block, slot: slotJson(block.slot) };
const blockOf = (block: BlockJson | null): ConditioningBlock | null =>
  block === null ? null : { ...block, slot: block.slot as Slot };

const BANDS = ['low', 'moderate', 'high'] as const;

function readinessJson(readiness: SmartReadiness): SmartPlanJson['readiness'] {
  const { level, band, score } = readiness.adjustment;
  if (level === 'none') return null;
  return {
    ...{ level, score, band: BANDS.find((each) => each === band) ?? null },
    sets_before: Object.fromEntries(readiness.uncut),
    patched: [...readiness.patched],
    cardio_before: blockJson(readiness.blockBefore),
  };
}

const readinessOfPlan = (json: SmartPlanJson['readiness']): SmartReadiness => ({
  adjustment:
    json === null ? AS_PLANNED : { level: json.level, band: json.band, score: json.score },
  uncut: new Map(Object.entries(json?.sets_before ?? {})),
  patched: json?.patched ?? [],
  blockBefore: blockOf(json?.cardio_before ?? null),
});

export function planOf(workout: SmartWorkout, frame: PlanFrame): SmartPlanJson {
  const { target, lifts, minutes, withRir, conditioning, readiness } = workout;
  return {
    ...{ day: frame.day, gym_id: frame.gymId, goal: frame.goal, level: frame.level },
    ...{ minutes, with_rir: withRir, focus: target.focus },
    muscles: target.muscles.map(({ muscle }) => muscle),
    lifts: lifts.map(({ slot, muscle, load }) => ({
      ...{ slot: slotJson(slot), muscle },
      load:
        load === null
          ? null
          : { kilograms: load.kilograms, source: load.source, is_held: load.isHeld },
    })),
    cardio: blockJson(conditioning),
    readiness: readinessJson(readiness),
  };
}

/** The workout a client sent back; what it was made for no longer matters. */
export function workoutOf(facts: SmartFacts, plan: SmartPlanJson): SmartWorkout {
  const unknown = { freshness: 1, weeklySets: 0, weeklyTarget: 0, lastTrainedAt: null };
  return {
    target: {
      ...{ focus: plan.focus, needs: [] },
      muscles: plan.muscles.map((muscle) => ({ muscle, ...unknown })),
    },
    lifts: plan.lifts.map(({ slot, muscle, load }) => ({
      ...{ slot: slot as Slot, muscle },
      exercise: exerciseOf(facts, slot.exercise ?? ''),
      load:
        load === null
          ? null
          : { kilograms: load.kilograms, source: load.source, isHeld: load.is_held },
    })),
    prescription: prescriptionFor(plan.goal, plan.level),
    ...{ withRir: plan.with_rir, minutes: plan.minutes, ahead: NOTHING_AHEAD },
    conditioning: blockOf(plan.cardio),
    readiness: readinessOfPlan(plan.readiness),
  };
}
