import type { FastifyInstance } from 'fastify';
import type { UserScope } from './db/user-scope.js';
import type { createPlanServices } from './composition.plans.js';
import { exerciseInfos, settingsByKey, kindsIn, type WriteContext } from './composition.shared.js';
import type { createWorkoutServices } from './composition.workouts.js';
import { createCardioLogService } from './features/cardio/cardio-log.js';
import { createCardioSettingsService } from './features/cardio/cardio-settings.js';
import { createCardioWeekService } from './features/cardio/cardio-week.js';
import { createCardioRepository } from './features/cardio/cardio.repository.js';
import { registerCardioRoutes } from './features/cardio/cardio.routes.js';
import { createDayNotesRepository } from './features/day-notes/day-notes.repository.js';
import { createDayNotesService } from './features/day-notes/day-notes.service.js';
import type { ExerciseCatalog } from './features/exercises/exercise-catalog.service.js';
import { createActiveGym } from './features/gyms/active-gym.js';
import { createGymsRepository } from './features/gyms/gyms.repository.js';
import { createPlanLoadsReader } from './features/percent-loads/percent-loads.js';
import { createPercentLoadsRepository } from './features/percent-loads/percent-loads.repository.js';
import { createRepLoadsService } from './features/percent-loads/rep-loads.service.js';
import { registerPlanCheckRoutes } from './features/plan-check/plan-check.routes.js';
import type { PlanCheckService } from './features/plan-check/plan-check.service.js';
import { createDayMoves } from './features/plan/day-moves.js';
import { createPlanRepository } from './features/plan/plan.repository.js';
import { registerPlanRoutes } from './features/plan/plan.routes.js';
import {
  createPlanService,
  type ExerciseNames,
  type PlanService,
} from './features/plan/plan.service.js';
import { registerRoutineWeekRoutes } from './features/plan/routine-week.routes.js';
import { createRoutineWeekService } from './features/plan/routine-week.service.js';
import { createRunDaysService } from './features/plan/run-days.service.js';
import { scheduleOf, weekSourcesOf } from './features/plan/week-sources.js';
import { createPlannedSessionsRepository } from './features/planned-sessions/planned-sessions.repository.js';
import { registerPlannedSessionsRoutes } from './features/planned-sessions/planned-sessions.routes.js';
import { createPlannedSessionsService } from './features/planned-sessions/planned-sessions.service.js';
import { createPlannedWeeks } from './features/planned-sessions/planned-weeks.js';
import { createProgramRunsService } from './features/program-runs/program-runs.service.js';
import { createReadinessRepository } from './features/readiness/readiness.repository.js';
import { createReadinessService } from './features/readiness/readiness.service.js';
import { createSettingsRepository } from './features/settings/settings.repository.js';
import { registerCardioTodayRoute } from './features/smart-workout/cardio-today.routes.js';
import { createCardioTodayService } from './features/smart-workout/cardio-today.service.js';
import { registerProgramDayRoutes } from './features/smart-workout/program-day.routes.js';
import { createProgramDayService } from './features/smart-workout/program-day.service.js';
import type { SmartDeps } from './features/smart-workout/smart-facts.js';
import { registerSmartWorkoutRoutes } from './features/smart-workout/smart-workout.routes.js';
import { createSmartWorkoutService } from './features/smart-workout/smart-workout.service.js';
import { createTrainingLogRepository } from './features/stats/training-log.repository.js';
import { moveBack, plannedToday, weekAround } from './features/week-planner/week-around.js';
import type { WeekPlannerDeps } from './features/week-planner/week-facts.js';
import { registerWeekPlannerRoutes } from './features/week-planner/week-planner.routes.js';
import { createWeekPlannerService } from './features/week-planner/week-planner.service.js';

/** The part of the composition root for what is planned on the days: the plan, its planner and cardio. */

/** The plan of the day, and the weights that planned percentages of the one-rep max come to. */
export function createPlanReads(scope: UserScope, catalog: ExerciseCatalog, now: () => Date) {
  const names: ExerciseNames = async (trx, ids) =>
    new Map([...(await catalog.facts(trx, ids))].map(([id, entry]) => [id, entry.name]));
  const loads = {
    repository: createPercentLoadsRepository(),
    exercises: catalog.facts,
    activeGym: createActiveGym(createGymsRepository(), now),
  };
  const planLoads = createPlanLoadsReader({ ...loads, now });
  const repository = createPlanRepository();
  return {
    planLoads,
    repLoads: createRepLoadsService({ ...loads, scope }),
    plan: createPlanService({ scope, repository, names, planLoads, now }),
  };
}

/** What stands on the days: planned sessions, notes, the run of a program and the week of routines. */
export function createScheduleServices(context: WriteContext) {
  return {
    plannedSessions: createPlannedSessionsService({
      ...context,
      repository: createPlannedSessionsRepository(),
    }),
    dayNotes: createDayNotesService({ ...context, repository: createDayNotesRepository() }),
    programRuns: createProgramRunsService(context),
    runDays: createRunDaysService({ ...context, repository: createPlanRepository() }),
    routineWeek: createRoutineWeekService({ ...context, repository: createPlanRepository() }),
  };
}

export type ScheduleServices = ReturnType<typeof createScheduleServices>;

/** Cardio reads the weekly plan, the exercises and the program's week through what is given here. */
export function createCardioServices(
  context: WriteContext,
  plan: PlanService,
  catalog: ExerciseCatalog,
  plannedSessions: ScheduleServices['plannedSessions'],
) {
  const repository = createCardioRepository();
  return {
    cardioSettings: createCardioSettingsService({ ...context, repository }),
    cardioLog: createCardioLogService({ ...context, repository }),
    cardioWeek: createCardioWeekService({
      scope: context.scope,
      repository,
      kinds: kindsIn(catalog),
      plannedBetween: plannedSessions.between,
      weekKind: plan.weekKind,
    }),
  };
}

/** The week planner reads the log, the gym, the program and the lifter's settings from here. */
export function weekPlannerDeps(context: WriteContext, catalog: ExerciseCatalog): WeekPlannerDeps {
  const activeGym = createActiveGym(createGymsRepository(), context.now);
  const plans = createPlanRepository();
  const settings = createSettingsRepository();
  return {
    ...context,
    store: createPlannedWeeks({ ...context, repository: createPlannedSessionsRepository() }),
    moves: createDayMoves({ ...context, repository: plans }),
    log: createTrainingLogRepository().workouts,
    infos: exerciseInfos(catalog),
    settings: async (trx, keys) =>
      new Map((await settings.byIds(trx, keys)).map((row) => [row.id, row.data.value])),
    equipment: async (trx) => (await activeGym(trx))?.equipment ?? null,
    lifting: async (trx, at) => {
      const { run, routineWeek } = await weekSourcesOf(plans, trx, at);
      return {
        run,
        routineDays: scheduleOf(routineWeek, at.today),
        routines: routineWeek.routines,
      };
    },
  };
}

/** What the planners write through. */
type PlannerWrites = Pick<ReturnType<typeof createPlanServices>, 'routineWrites'> &
  Pick<ReturnType<typeof createWorkoutServices>, 'workoutWrites' | 'liveWorkouts'>;

/** What is planned around the lifter: their week, and the workout put together for a day of it. */
export function createPlanners(
  context: WriteContext,
  catalog: ExerciseCatalog,
  plan: PlanService,
  { routineWrites, workoutWrites, liveWorkouts }: PlannerWrites,
) {
  const week = weekPlannerDeps(context, catalog);
  const gyms = createGymsRepository();
  const activeGym = createActiveGym(gyms, context.now);
  const smart: SmartDeps = {
    ...context,
    week: (trx, today) => weekAround(week, trx, today),
    exercises: catalog.all,
    gyms: async (trx) => ({
      now: await activeGym(trx),
      own: (await gyms.list(trx)).map(({ id, data }) => ({ id, ...data })),
    }),
    settings: settingsByKey,
    saveItem: week.store.save,
    saveRoutine: routineWrites.create,
  };
  return {
    readiness: createReadinessService({
      ...{ ...context, settings: settingsByKey },
      repository: createReadinessRepository(),
      planned: (trx, today) => plannedToday(week, trx, today),
      moveBack: (trx, userId, move) => moveBack(week, trx, userId, move),
    }),
    weekPlanner: createWeekPlannerService(week),
    smartWorkout: createSmartWorkoutService(smart),
    cardioToday: createCardioTodayService(smart),
    adaptedDays: createProgramDayService({
      ...smart,
      dayPlan: plan.dayPlan,
      startDay: workoutWrites.start,
      swapSlots: async (userId, workoutId, swaps) => {
        const kind = 'swap_exercise' as const;
        const changes = swaps.map((swap) => ({ kind, ...swap, lasting: false }));
        await liveWorkouts.change(userId, workoutId, changes);
      },
    }),
  };
}

/** What is planned: today, the weekly plan, its planner, the week of routines and cardio. */
export function registerSchedule(
  app: FastifyInstance,
  services: ScheduleServices &
    ReturnType<typeof createPlanners> &
    ReturnType<typeof createCardioServices> & {
      plan: PlanService;
      planCheck: PlanCheckService;
      now: () => Date;
    },
): void {
  registerPlanRoutes(app, services.plan, services.now);
  registerPlanCheckRoutes(app, services.planCheck);
  registerPlannedSessionsRoutes(app, services.plannedSessions, services.now);
  registerWeekPlannerRoutes(app, services.weekPlanner);
  registerSmartWorkoutRoutes(app, services.smartWorkout);
  registerCardioTodayRoute(app, services.cardioToday);
  registerProgramDayRoutes(app, services.adaptedDays);
  registerRoutineWeekRoutes(app, services.routineWeek);
  registerCardioRoutes(app, services, services.now);
}
