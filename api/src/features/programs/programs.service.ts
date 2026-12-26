import type { PlanLoadsReader } from '../../db/plan-loads.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import { planDays, planTechniques, planWeeks } from '../../engine/catalog/plan-week.js';
import { programSlots } from '../../engine/loads/plan-loads.js';
import { cycleDaysOf } from '../../engine/plan/days-per-week.js';
import type { JsonRecord, SlotChangeRef } from '../../engine/plan/program-day.js';
import {
  flat,
  withPlanLoads,
  type ProgramResource,
  type ProgramSummaryResource,
  type ProgramWeekResource,
} from '../../model/resources.js';
import type { ProgramParts, ProgramsRepository } from './programs.repository.js';

export interface ProgramsService {
  list(userId: string): Promise<ProgramSummaryResource[]>;
  get(userId: string, id: string): Promise<ProgramResource | null>;
  /** A week (from 1) as the lifter trains it; null for a program or a week that is not there. */
  week(userId: string, id: string, week: number): Promise<ProgramWeekResource | null>;
}

/** The lifter's changes of slots, as the rules of a program day read them. */
const changesOf = (parts: ProgramParts): SlotChangeRef[] =>
  parts.changes.map(({ data }) => ({
    slotId: data.slot_id,
    cycle: data.cycle,
    weekNumber: data.week_number,
    dayId: data.day_id,
    patch: data.patch,
    changedAt: data.changed_at,
  }));

/** One program as the read and write endpoints answer it, its percentages with weights. */
export async function programResourceOf(
  planLoads: PlanLoadsReader,
  trx: UserTransaction,
  parts: ProgramParts,
): Promise<ProgramResource> {
  const cycle = parts.run?.data.cycle ?? 1;
  const [loads] = await planLoads(trx, [
    programSlots(parts.program.data.document, changesOf(parts), cycle),
  ]);
  return {
    ...flat(parts.program),
    run: parts.run === null ? null : flat(parts.run),
    changes: parts.changes.map(flat),
    trained: { week: parts.trained.week, day_ids: [...parts.trained.dayIds] },
    ...withPlanLoads(loads),
  };
}

/** One week of a program with the lifter's changes in it; null where there is no such week. */
async function weekResourceOf(
  planLoads: PlanLoadsReader,
  trx: UserTransaction,
  parts: ProgramParts,
  weekNumber: number,
): Promise<ProgramWeekResource | null> {
  const document: JsonRecord = parts.program.data.document;
  const weekList = planWeeks(document);
  const week = weekList[weekNumber - 1];
  if (week === undefined) return null;
  const cycle = parts.run?.data.cycle ?? 1;
  const days = planDays(document, weekNumber, { changes: changesOf(parts), cycle });
  const [loads] = await planLoads(trx, [days.flatMap((day) => day.slots)]);
  const { description, effort } = document;
  return {
    program_id: parts.program.id,
    name: parts.program.data.name,
    description: typeof description === 'string' ? description : null,
    ...(effort !== undefined && { effort }),
    cycle_days: cycleDaysOf(document),
    cycle,
    techniques: planTechniques(document),
    week_list: weekList,
    week: { ...week, days: days as ProgramWeekResource['week']['days'] },
    ...withPlanLoads(loads),
  };
}

export function createProgramsService(
  scope: UserScope,
  repository: ProgramsRepository,
  planLoads: PlanLoadsReader,
): ProgramsService {
  return {
    list: (userId) =>
      scope(userId, async (trx) =>
        (await repository.list(trx)).map(({ program, run }) => ({
          id: program.id,
          updated_at: program.updatedAt,
          name: program.data.name,
          run: run === null ? null : flat(run),
        })),
      ),
    get: (userId, id) =>
      scope(userId, async (trx) => {
        const parts = await repository.get(trx, id);
        return parts === null ? null : programResourceOf(planLoads, trx, parts);
      }),
    week: (userId, id, week) =>
      scope(userId, async (trx) => {
        const parts = await repository.get(trx, id);
        return parts === null ? null : weekResourceOf(planLoads, trx, parts, week);
      }),
  };
}
