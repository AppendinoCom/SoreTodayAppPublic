import type { UserTransaction } from '../../db/user-scope.js';
import type { LifterCalendar } from '../../engine/calendar/lifter-calendar.js';
import type { OverviewRun } from '../../engine/coaching/client-overview.js';
import { resolveRunDay, weekCount } from '../../engine/plan/program-day.js';
import { startsOnOf } from '../../engine/plan/run-position.js';
import { createPlanRepository } from './plan.repository.js';
import { runCycleOf } from './run-cycle.js';

const plan = createPlanRepository();

/**
 * The client's active run as the overview tells it: the week they are in (the one of the day up
 * next), the day a run still to come begins, and the days they skipped since `since`.
 */
export async function overviewRunOf(
  trx: UserTransaction,
  today: string,
  calendar: LifterCalendar,
  since: string,
): Promise<OverviewRun | null> {
  const active = await plan.activeRun(trx);
  if (active === null) return null;
  const cycle = await runCycleOf(plan, trx, active);
  const run = active.run.data;
  const weeks = Array.isArray(cycle.document['weeks']) ? cycle.document['weeks'].length : 0;
  return {
    programId: active.program.id,
    programName: active.program.data.name,
    cycle: run.cycle,
    week: cycle.progress.next?.weekNumber ?? weekCount(cycle.document),
    weeks: weeks > 0 ? weeks : null,
    paused: run.paused_at !== null,
    startsOn: startsOnOf(run.started_at, today, calendar),
    skipped: run.skipped_days
      .filter((s) => s.cycle === run.cycle && s.skipped_at >= since)
      .map((s) => ({
        at: s.skipped_at,
        weekNumber: s.week_number,
        dayId: s.day_id,
        dayName:
          resolveRunDay(cycle.document, cycle.changes, {
            cycle: run.cycle,
            weekNumber: s.week_number,
            dayId: s.day_id,
          })?.name ?? null,
      })),
  };
}
