import type { components } from '../../api/generated/schema';
import type { AdaptedDay, LiveWorkout, SmartPlan } from '../../api/types';
import { standInsOf, type SlotStandIn } from '../../smart/adaptedDay';
import { FOCUS_LABEL, FOCUS_NAME, type PlannedSmart } from '../../smart/smartPath';

type Schemas = components['schemas'];
export type CardioStart = NonNullable<Schemas['StartWorkoutInput']['cardio']>;

/** What a workout begins from. */
export type BeginRequest =
  | { from: 'empty' }
  | { from: 'routine'; routineId: string }
  /** The day the active program is up to. */
  | { from: 'next-day' }
  /** Any day of the running program, by week and day; `asPlanned` whatever the gym lacks. */
  | { from: 'day'; programId: string; week: number; dayId: string; asPlanned?: boolean }
  /** A day of the program with other exercises in some of its slots, this once. */
  | { from: 'adapted'; programId: string; week: number; dayId: string; swaps: SlotStandIn[] }
  /** A cardio item of the weekly plan, and the workout it already became, if any. */
  | { from: 'planned'; sessionId: string; name: string | null; workoutId: string | null }
  /** A cardio session of its own: part by part, or free towards a goal or nothing. */
  | { from: 'cardio'; name: string; cardio: CardioStart }
  /** The exercises of a past workout again. */
  | { from: 'workout'; workoutId: string }
  /** A Smart workout as it was put together, and the item of the weekly plan it is for. */
  | { from: 'proposal'; plan: SmartPlan; sessionId: string | null };

/** What a start button is for: a workout, or a Smart one of the weekly plan still to be put together. */
export type StartRequest = BeginRequest | ({ from: 'smart' } & PlannedSmart);

export function startPath({ from }: BeginRequest): string {
  if (from === 'proposal') return '/v1/smart-workout/start';
  return from === 'adapted' ? '/v1/smart-workout/program-day/start' : '/v1/workouts';
}

/** The body of what `startPath` takes; the id made here makes a repeated send harmless. */
export function startBody(request: BeginRequest, id: string): Record<string, unknown> {
  switch (request.from) {
    case 'empty':
      return { id };
    case 'routine':
      return { id, routine_id: request.routineId };
    case 'next-day':
      return { id, program_day: true };
    case 'day':
      return { id, week_number: request.week, day_id: request.dayId };
    case 'adapted':
      return { id, week_number: request.week, day_id: request.dayId, swaps: request.swaps };
    case 'planned':
      return {
        id,
        planned_session_id: request.sessionId,
        ...(request.name && { name: request.name }),
      };
    case 'cardio':
      return { id, name: request.name, cardio: request.cardio };
    case 'workout':
      return { id, repeat_workout_id: request.workoutId };
    case 'proposal':
      return {
        ...{ id, plan: request.plan },
        ...(request.sessionId && { planned_session_id: request.sessionId }),
      };
  }
}

/** The day with what stands in for the exercises the gym cannot do. */
export const adaptedStart = (day: AdaptedDay): BeginRequest => ({
  ...{ from: 'adapted', programId: day.program_id, week: day.week_number, dayId: day.day_id },
  swaps: standInsOf(day),
});

/**
 * A Smart workout carries its name and no plan of the lifter's; for any focus, any of them. One
 * started in the app has the name in the lifter's language.
 */
function isSmartFor({ name }: LiveWorkout, { focus }: PlannedSmart): boolean {
  if (focus === null) return Boolean(name?.startsWith('Smart · '));
  return [FOCUS_NAME[focus], FOCUS_LABEL[focus]].some((label) => name === `Smart · ${label}`);
}

/** Whether what is asked for is the workout already going on: then it is simply opened. */
export const isSameTraining = (request: StartRequest, running: LiveWorkout): boolean =>
  (request.from === 'planned' && running.id === request.workoutId) ||
  (request.from === 'smart' && isSmartFor(running, request)) ||
  ((request.from === 'day' || request.from === 'adapted') &&
    running.program_id === request.programId &&
    running.week_number === request.week &&
    running.day_id === request.dayId);

/** Whether anything was done in it that finishing it would keep. */
export const hasWork = (workout: LiveWorkout): boolean =>
  workout.exercises.some((exercise) => exercise.lines.some((line) => line.logged !== null));
