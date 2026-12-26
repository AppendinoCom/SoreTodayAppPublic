import type { CardioCoach } from '../../engine/generator/conditioning.js';
import type { LoadInput } from '../../engine/generator/load-advice.js';
import type { Level } from '../../engine/generator/prescription.js';
import { AS_PLANNED } from '../../engine/generator/readiness.js';
import type { SessionChoice } from '../../engine/generator/session-target.js';
import { smartDay, type SmartDay } from '../../engine/generator/smart-day.js';
import { nearestMinutes, readinessOf } from '../../engine/generator/smart-settings.js';
import type { SmartRequest } from '../../engine/generator/smart.js';
import { readGymWeights } from '../../engine/loads/gym-weights-of.js';
import type { TrainingGoal } from '../../engine/cardio/prefs.js';
import { localDay } from '../../engine/calendar/lifter-calendar.js';
import { gridOf } from '../../engine/tips/sheet-tips.js';
import { blockMinutesOf } from '../../engine/week-planner/item.js';
import type { LiftExercise } from '../../engine/generator/lift-exercise.js';
import { gymOf, type NamedGym, type SmartFacts } from './smart-facts.js';
import type { SmartWish } from './smart-workout.schemas.js';

/** Turning what the lifter asked for and what is known of them into the generator's request. */

/** The weights a gym has for an exercise, with its own plates over the lifter's. */
function loadsAt({ settings: { tips } }: SmartFacts, gym: NamedGym | null) {
  const plates = readGymWeights(gym?.weights).plates ?? tips.plates;
  const settings = { ...tips, plates };
  return {
    barWeight: plates.bar,
    gridOf: (exercise: LiftExercise) => gridOf({ exercise, inputMode: 'numeric', settings, gym }),
  };
}

/** What the cardio of a workout of `day` is planned from. */
export function coachFor(
  facts: SmartFacts,
  gym: NamedGym | null,
  { day, moment, goal }: { day: string; moment: Date; goal: TrainingGoal },
): CardioCoach {
  return {
    ...{ goal, now: moment, prefs: facts.cardioPrefs, history: facts.cardio },
    items: gym?.equipment ?? null,
    minutesLeft: facts.cardioMinutesLeft,
    plannedMinutes: blockMinutesOf(facts.stored.filter((item) => item.day === day)),
  };
}

/** What the weight of an exercise the lifter chose is worked out from. */
export const loadInputFor = (facts: SmartFacts, gym: NamedGym | null, level: Level): LoadInput => ({
  ...{ workouts: facts.workouts, exercises: facts.exercises, now: facts.now.getTime(), level },
  ...loadsAt(facts, gym),
});

const choiceOf = ({ focus, muscles }: SmartWish, planned: SmartDay['focus']): SessionChoice => {
  if (muscles !== undefined) return { kind: 'muscles', muscles };
  const asked = focus ?? planned;
  return asked === null ? { kind: 'auto' } : { kind: 'focus', focus: asked };
};

/** The day decides the first proposal, so it stays the same however often it is looked at. */
function seedOf(day: string, shuffles: number): number {
  const year = Number(day.slice(0, 4));
  const first = Date.parse(`${day.slice(0, 4)}-01-01T00:00:00Z`);
  const ofYear = Math.round((Date.parse(`${day}T00:00:00Z`) - first) / 86_400_000) + 1;
  return year * 1000 + ofYear + shuffles * 7919;
}

export interface AskedWorkout {
  request: SmartRequest;
  day: SmartDay;
  gym: NamedGym | null;
}

export function askedWorkout(facts: SmartFacts, wish: SmartWish): AskedWorkout {
  const { settings, training, advice, rawSettings } = facts;
  const gym = gymOf(facts, wish.gym_id);
  const day = smartDay({
    ...facts,
    ...{ training, advice },
    todays: facts.stored.filter((item) => item.day === facts.today),
    againToday: wish.again_today === true,
    planAsUsual: wish.plan_as_usual === true,
  });
  const { moment } = day;
  const { goal, ...coach } = coachFor(facts, gym, {
    ...{ day: day.day, moment, goal: settings.profile.goal },
  });
  return {
    ...{ day, gym },
    request: {
      ...{ exercises: facts.exercises, workouts: facts.workouts, calendar: facts.calendar, gym },
      ...{ now: moment, recovery: day.recovery, ahead: day.ahead, coach },
      minutes: nearestMinutes(wish.minutes ?? settings.sessionMinutes),
      profile: { ...settings.profile, goal },
      taste: settings.taste,
      choice: choiceOf(wish, day.focus),
      seed: seedOf(localDay(moment, facts.calendar), wish.shuffles ?? 0),
      ...loadsAt(facts, gym),
      // The day's answer is today's only.
      readiness: day.isToday ? readinessOf(rawSettings, facts.today, facts.workoutIds) : AS_PLANNED,
    },
  };
}
