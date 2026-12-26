import { planConditioning } from '../../engine/generator/conditioning.js';
import * as edits from '../../engine/generator/edits.js';
import { neverPicked } from '../../engine/generator/appeal.js';
import { exerciseUse } from '../../engine/generator/past.js';
import { smartWorkout, type SmartWorkout } from '../../engine/generator/smart.js';
import { gymItemsOf } from '../../engine/library/gym-items.js';
import { rankSubstitutes } from '../../engine/library/substitutes.js';
import { freshnessFrom, muscleRecovery } from '../../engine/stats/recovery.js';
import type { UserTransaction } from '../../db/user-scope.js';
import { ApiError } from '../../plugins/api-error.js';
import { exerciseOf, gymOf, readFacts, type SmartDeps, type SmartFacts } from './smart-facts.js';
import { workoutOf } from './smart-plan.js';
import { askedWorkout, coachFor, loadInputFor } from './smart-request.js';
import { begun, startSmart } from './smart-start.js';
import { proposalView, workoutView } from './smart-view.js';
import type {
  SmartChange,
  SmartPlanJson,
  SmartProposalJson,
  SmartWish,
  SmartWorkoutJson,
  StartSmart,
  SubstitutesJson,
} from './smart-workout.schemas.js';

export interface SmartWorkoutService {
  /** The day a workout is for and the workout, for what the lifter asked for. */
  propose(userId: string, wish: SmartWish): Promise<SmartProposalJson>;
  change(userId: string, plan: SmartPlanJson, change: SmartChange): Promise<SmartWorkoutJson>;
  /** What could stand in for an exercise of the workout, best first. */
  substitutes(userId: string, plan: SmartPlanJson, slotId: string): Promise<SubstitutesJson>;
  /** Answers the id of the workout begun. */
  start(userId: string, start: StartSmart): Promise<string>;
  /** Keeps the workout as a routine and answers its id. */
  save(userId: string, plan: SmartPlanJson): Promise<string>;
}

const SUBSTITUTES = 8;

function placeOf(workout: SmartWorkout, slotId: string): number {
  const index = edits.placeOfSlot(workout, slotId);
  if (index < 0) throw new ApiError(404, 'not_found', 'The workout has no such slot');
  return index;
}

/** The cardio asked for by hand: planned for the body as it is now, whatever the lifting. */
function withCardio(
  facts: SmartFacts,
  workout: SmartWorkout,
  plan: SmartPlanJson,
  choice: Extract<SmartChange, { kind: 'cardio' }>['choice'],
): SmartWorkout {
  const gym = gymOf(facts, plan.gym_id);
  const coach = coachFor(facts, gym, { day: plan.day, moment: facts.now, goal: plan.goal });
  const recovery = muscleRecovery(facts.workouts, facts.infoOf, facts.now);
  const block = planConditioning(coach, {
    ...{ choice, sessionMinutes: plan.minutes, focus: null },
    freshnessOf: freshnessFrom(recovery),
  });
  return edits.withConditioning(workout, block);
}

function changed(facts: SmartFacts, plan: SmartPlanJson, change: SmartChange): SmartWorkout {
  const workout = workoutOf(facts, plan);
  if (change.kind === 'cardio') return withCardio(facts, workout, plan, change.choice);
  const input = () => loadInputFor(facts, gymOf(facts, plan.gym_id), plan.level);
  if (change.kind === 'add')
    return edits.withAddedLift(workout, exerciseOf(facts, change.exercise_id), input());
  const index = placeOf(workout, change.slot_id);
  switch (change.kind) {
    case 'remove':
      return edits.withoutLift(workout, index);
    case 'move':
      return edits.movedLift(workout, index, Math.min(change.to, workout.lifts.length - 1));
    case 'sets':
      return edits.withSetCount(workout, index, change.count);
    case 'replace':
      return edits.replacedLift(workout, index, exerciseOf(facts, change.exercise_id), input());
  }
}

function standIns(facts: SmartFacts, plan: SmartPlanJson, slotId: string): SubstitutesJson {
  const workout = workoutOf(facts, plan);
  const { exercise } = workout.lifts[placeOf(workout, slotId)]!;
  const gym = gymOf(facts, plan.gym_id);
  const trained = new Set(exerciseUse(facts.workouts).keys());
  const inPlan = workout.lifts.map((lift) => lift.exercise.id);
  const ranked = rankSubstitutes(exercise, [...facts.exercises.values()], {
    ...{ gym: gym === null ? null : gymItemsOf(gym.equipment), trained, limit: SUBSTITUTES },
    except: new Set([...inPlan, ...neverPicked(facts.settings.taste)]),
  });
  return {
    exercises: ranked.map((each) => ({
      ...{ exercise_id: each.id, name: each.name, trained: trained.has(each.id) },
      ...{ movement_id: each.movement_id, thumbnail_url: each.thumbnail_url },
      ...{ primary_muscles: [...each.primary_muscles], equipment: [...each.equipment] },
    })),
  };
}

export function createSmartWorkoutService(deps: SmartDeps): SmartWorkoutService {
  const withFacts = <T>(
    userId: string,
    today: string | undefined,
    work: (facts: SmartFacts, trx: UserTransaction) => T | Promise<T>,
  ): Promise<T> => deps.scope(userId, async (trx) => work(await readFacts(deps, trx, today), trx));
  return {
    propose: (userId, wish) =>
      withFacts(userId, wish.today, (facts) => {
        const asked = askedWorkout(facts, wish);
        const isOpen = facts.advice.continueId !== null;
        return proposalView(facts, asked, wish, isOpen ? null : smartWorkout(asked.request));
      }),
    change: (userId, plan, change) =>
      withFacts(userId, undefined, (facts) => {
        const { day, gym_id: gymId, goal, level } = plan;
        return workoutView(facts, changed(facts, plan, change), { day, gymId, goal, level });
      }),
    substitutes: (userId, plan, slotId) =>
      withFacts(userId, undefined, (facts) => standIns(facts, plan, slotId)),
    async start(userId, start) {
      const isManaged = await deps.isManaged(userId);
      return withFacts(userId, undefined, (facts, trx) =>
        startSmart(deps, trx, { userId, facts, isManaged }, start),
      );
    },
    async save(userId, plan) {
      const made = await withFacts(userId, undefined, (facts) => begun(facts, plan, ''));
      const slots = (made.plan['slots'] as Record<string, unknown>[]).map((slot) =>
        Object.fromEntries(Object.entries(slot).filter(([key]) => key !== 'id')),
      );
      const progression = made.plan['progression'];
      const routine = await deps.saveRoutine(userId, {
        ...{ name: made.title, slots },
        progression: typeof progression === 'string' ? progression : null,
      });
      return routine.id;
    },
  };
}
