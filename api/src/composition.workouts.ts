import type { FastifyInstance } from 'fastify';
import type { UserTransaction } from './db/user-scope.js';
import type { ExerciseLibrary } from './library/exercise-library.js';
import { exerciseInfos, settingsByKey, type WriteContext } from './composition.shared.js';
import type { ExerciseCatalog } from './features/exercises/exercise-catalog.service.js';
import { createExerciseDetailReader } from './features/exercises/exercise-detail.js';
import { createExercisesRepository } from './features/exercises/exercises.repository.js';
import { registerExercisesRoutes } from './features/exercises/exercises.routes.js';
import { createExercisesService } from './features/exercises/exercises.service.js';
import { registerExerciseWritesRoutes } from './features/exercises/exercises.write.routes.js';
import { createExerciseWritesService } from './features/exercises/exercises.write.service.js';
import { registerExerciseNotesRoutes } from './features/exercises/notes/notes.routes.js';
import {
  createNotesStore,
  noteView,
  type NotesStore,
} from './features/exercises/notes/notes.store.js';
import { createActiveGym } from './features/gyms/active-gym.js';
import { createGymsRepository } from './features/gyms/gyms.repository.js';
import type { RepLoadsService } from './features/percent-loads/rep-loads.service.js';
import { registerRepLoadsRoutes } from './features/percent-loads/rep-loads.routes.js';
import type { PlanService } from './features/plan/plan.service.js';
import { createPlannedSessionsRepository } from './features/planned-sessions/planned-sessions.repository.js';
import { createPlannedStarts } from './features/planned-sessions/planned-start.js';
import { createPlannedWeeks } from './features/planned-sessions/planned-weeks.js';
import { createEaseStart } from './features/readiness/readiness-start.js';
import { createReadinessRepository } from './features/readiness/readiness.repository.js';
import type { RoutinesRepository } from './features/routines/routines.repository.js';
import { createSettingsRepository } from './features/settings/settings.repository.js';
import { createLighterDays } from './features/week-planner/lighter-days.js';
import { registerLastTimeRoute } from './features/workouts/last-time/last-time.routes.js';
import { createAlternativesService } from './features/workouts/live/alternatives.js';
import { createLiveWorkoutRepository } from './features/workouts/live/live.repository.js';
import {
  registerAlternativesRoute,
  registerLiveWorkoutRoutes,
} from './features/workouts/live/live.routes.js';
import { createLiveWorkoutService } from './features/workouts/live/live.service.js';
import { registerWorkoutSummaryRoutes } from './features/workouts/summary/summary.routes.js';
import { createWorkoutSummaryService } from './features/workouts/summary/summary.service.js';
import type { WorkoutsRepository } from './features/workouts/workouts.repository.js';
import { registerWorkoutsRoutes } from './features/workouts/workouts.routes.js';
import { createWorkoutsService } from './features/workouts/workouts.service.js';
import { createWorkoutWritesRepository } from './features/workouts/workouts.write.repository.js';
import { registerWorkoutWritesRoutes } from './features/workouts/workouts.write.routes.js';
import { createWorkoutWritesService } from './features/workouts/workouts.write.service.js';

/** The part of the composition root for training: workouts and the exercises in them. */

/** The notes on exercises, by exercise, as the API answers them. */
const notesByExercise =
  (notes: NotesStore) => async (trx: UserTransaction, exerciseIds: readonly string[]) => {
    const all = await notes.of(trx, exerciseIds);
    return new Map(
      exerciseIds.map((id) => [id, all.filter((note) => note.exerciseId === id).map(noteView)]),
    );
  };

/** Reading, starting, training and changing workouts. */
export function createWorkoutServices(
  context: WriteContext,
  reads: WorkoutsRepository,
  routines: RoutinesRepository,
  plan: PlanService,
  catalog: ExerciseCatalog,
) {
  const live = createLiveWorkoutRepository();
  const notes = createNotesStore(context);
  const routine = routines.get;
  const plans = { workoutPlan: plan.workoutPlan, run: plan.plannedRun, routine };
  const training = { reads, live, facts: catalog.facts, ...plans };
  const activeGym = createActiveGym(createGymsRepository(), context.now);
  const plannedSessions = { ...context, repository: createPlannedSessionsRepository() };
  const starts = createPlannedStarts(plannedSessions);
  const weeks = createPlannedWeeks(plannedSessions);
  return {
    workouts: createWorkoutsService(context.scope, reads, plan.plannedSlots),
    workoutWrites: createWorkoutWritesService({
      ...context,
      repository: createWorkoutWritesRepository(),
      reads,
      routine,
      nextProgramDay: plan.nextProgramDay,
      programDay: plan.programDay,
      plannedItem: starts.item,
      linkPlanned: starts.link,
      openOfDay: live.openOfDay,
      plannedSlots: plan.plannedSlots,
      lighterDay: createLighterDays({ store: weeks, infos: exerciseInfos(catalog) }),
      easeStart: createEaseStart({
        ...{ ...context, settings: settingsByKey },
        repository: createReadinessRepository(),
      }),
    }),
    liveWorkouts: createLiveWorkoutService({
      ...context,
      ...training,
      ...{ notes, notesOn: notesByExercise(notes) },
      activeGym,
      settings: async (trx, names) => {
        const rows = await createSettingsRepository().byIds(trx, names);
        return new Map(rows.map((row) => [row.id, row.data.value]));
      },
    }),
    lastTime: { scope: context.scope, now: context.now },
    alternatives: createAlternativesService({
      ...{ scope: context.scope, reads, live, ...plans },
      exercises: catalog.all,
      activeGym,
    }),
    workoutSummary: createWorkoutSummaryService({
      ...context,
      ...{ reads, live, facts: catalog.facts, routine, routines: routines.list },
      notesOn: async (trx, ids) =>
        (await notes.of(trx, ids)).map((note) => ({ ...note, view: noteView(note) })),
    }),
  };
}

/** Exercises: the library's with the lifter's own over them, and the notes on them. */
export function createExerciseServices(
  context: WriteContext,
  repository: ReturnType<typeof createExercisesRepository>,
  catalog: ExerciseCatalog,
  library: ExerciseLibrary,
) {
  return {
    exercises: createExercisesService(
      ...([context.scope, repository, catalog] as const),
      createExerciseDetailReader(repository, library),
    ),
    exerciseWrites: createExerciseWritesService({
      ...context,
      repository: createExercisesRepository(),
      library,
    }),
    exerciseNotes: { ...context, store: createNotesStore(context) },
  };
}

export function registerWorkouts(
  app: FastifyInstance,
  services: ReturnType<typeof createWorkoutServices>,
): void {
  registerWorkoutsRoutes(app, services.workouts);
  registerWorkoutWritesRoutes(app, services.workoutWrites);
  registerLiveWorkoutRoutes(app, services.liveWorkouts);
  registerAlternativesRoute(app, services.alternatives);
  registerWorkoutSummaryRoutes(app, services.workoutSummary);
  registerLastTimeRoute(app, services.lastTime);
}

export function registerExercises(
  app: FastifyInstance,
  services: ReturnType<typeof createExerciseServices> & { repLoads: RepLoadsService },
): void {
  registerExercisesRoutes(app, services.exercises);
  registerRepLoadsRoutes(app, services.repLoads);
  registerExerciseWritesRoutes(app, services.exerciseWrites);
  registerExerciseNotesRoutes(app, services.exerciseNotes);
}
