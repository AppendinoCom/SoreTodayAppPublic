import { readLifterCalendar } from './db/lifter-calendar.js';
import type { UserScope } from './db/user-scope.js';
import { localDay } from './engine/calendar/lifter-calendar.js';
import type { JsonRecord } from './engine/plan/program-day.js';
import { runWaits } from './engine/plan/run-position.js';
import type { ExerciseCatalog } from './features/exercises/exercise-catalog.service.js';
import {
  createPlanCheckService,
  type CheckedPlan,
  type PlanCheckService,
} from './features/plan-check/plan-check.service.js';
import { createPlanRepository } from './features/plan/plan.repository.js';
import type { ProgramsRepository } from './features/programs/programs.repository.js';
import type { RoutinesRepository } from './features/routines/routines.repository.js';
import { createSettingsRepository } from './features/settings/settings.repository.js';
import type { DecodedRow } from './model/decode.js';

/** The part of the composition root for the plan check: it reads plans of every kind. */

interface PlanCheckContext {
  scope: UserScope;
  now: () => Date;
  catalog: ExerciseCatalog;
  programs: ProgramsRepository;
  routines: RoutinesRepository;
}

const planOf = ({ id, data }: DecodedRow<'programs'> | DecodedRow<'routines'>): CheckedPlan => ({
  id,
  name: data.name,
  document: data.document as JsonRecord,
});

export function createPlanCheck(context: PlanCheckContext): PlanCheckService {
  const { scope, now, catalog, programs, routines } = context;
  const plans = createPlanRepository();
  const settings = createSettingsRepository();
  return createPlanCheckService({
    scope,
    exercises: catalog.facts,
    settings: async (trx, keys) =>
      new Map((await settings.byIds(trx, keys)).map((row) => [row.id, row.data.value])),
    program: async (trx, id) => {
      const parts = await programs.get(trx, id);
      return parts === null ? null : planOf(parts.program);
    },
    routine: async (trx, id) => {
      const row = await routines.get(trx, id);
      return row === null ? null : planOf(row);
    },
    followed: async (trx) => {
      const active = await plans.activeRun(trx);
      if (active === null) return null;
      const calendar = await readLifterCalendar(trx);
      const waits = runWaits(active.run.data, localDay(now(), calendar), calendar);
      return waits ? null : planOf(active.program);
    },
    week: async (trx) => {
      const days = await plans.weekPlan(trx);
      const ids = [...new Set(days.map(({ data }) => data.routine_id))];
      const known = new Map((await plans.routines(trx, ids)).map((row) => [row.id, planOf(row)]));
      return new Map(
        days.flatMap(({ id, data }) => {
          const routine = known.get(data.routine_id);
          return routine === undefined ? [] : [[Number(id), routine] as const];
        }),
      );
    },
  });
}
