import type { UserTransaction } from '../../db/user-scope.js';
import { localDay } from '../../engine/calendar/lifter-calendar.js';
import { sumBy } from '../../engine/stats/log.js';
import {
  aimOf,
  gradedAs,
  muscleLoads,
  outlookOf,
  weeklyRange,
  type TrainingAim,
} from '../../engine/stats/muscle-load.js';
import {
  muscleSources,
  musclesOverTime,
  muscleWork,
  regionSplit,
  type MuscleSource,
  type MuscleWorkEntry,
} from '../../engine/stats/muscle-period.js';
import { planComparison, runningWeek } from '../../engine/stats/muscle-plan.js';
import { muscleProgress } from '../../engine/stats/muscle-progress.js';
import { primaryReach } from '../../engine/stats/muscles.js';
import {
  bucketsOf,
  daysBetween,
  isWithin,
  pastWeeks,
  periodOfDays,
  wholeWeeksOf,
  type DaySpan,
  type StatsPeriod,
} from '../../engine/stats/period.js';
import { partRecovery } from '../../engine/stats/part-recovery.js';
import { muscleRecovery } from '../../engine/stats/recovery.js';
import { halfOf, progressWindow } from '../../engine/stats/strength-trend.js';
import {
  periodOfLog,
  planFacts,
  volumesOf,
  type ProgressDeps,
  type TrainingLog,
} from './progress-log.js';
import { named, nameOf, namesOfWorkouts, type MusclesQuery } from './progress-views.js';

/** What the pages of the muscles read, worked out of the log. */

/** The goal and level the ranges are for, and whether the lifter chose them. */
async function aimOfLifter(deps: ProgressDeps, trx: UserTransaction) {
  const profile = await deps.repository.profile(trx);
  return {
    ...aimOf(profile),
    isGoalSet: profile.goal !== null,
    isLevelSet: profile.level !== null,
  };
}

function periodOfMuscles(log: TrainingLog, { weeks, days, isPast }: MusclesQuery): StatsPeriod {
  const span = days ?? (isPast ? pastWeeks(weeks ?? 1, log.today, log.calendar) : null);
  return span === null ? periodOfLog(log, weeks) : periodOfDays(span, log.today, log.firstDay);
}

const RECENT_WEEKS = 4;

/** What the last four weeks gave each muscle, over the weeks the log covers of them. */
function recentLoads(log: TrainingLog, work: readonly MuscleWorkEntry[], aim: TrainingAim) {
  const window = progressWindow(log.now, RECENT_WEEKS);
  const recent = work.filter((entry) => halfOf(entry.startedAt, window) === 'recent');
  const covered = log.firstDay === null ? 0 : (daysBetween(log.firstDay, log.today) + 1) / 7;
  const weeks = Math.min(RECENT_WEEKS, Math.max(1, covered));
  const loadOf = muscleLoads(recent, weeks, aim);
  const status = new Map(
    muscleProgress(log.workouts, log.infoOf, window, log.documents).map(
      ({ muscle, lifts, ...stands }) => [
        muscle,
        { ...stands, lifts: lifts.map((lift) => named(log, lift)) },
      ],
    ),
  );
  return (muscle: string) => {
    const progress = status.get(muscle) ?? null;
    const load = loadOf(muscle);
    const sets = sumBy(
      recent.filter((entry) => entry.muscle === muscle),
      (entry) => entry.sets,
    );
    return {
      progress,
      recent: {
        setsPerWeek: load?.setsPerWeek ?? sets / weeks,
        load: load?.state ?? null,
        outlook: outlookOf(aim.goal, sets, load?.state ?? null, progress?.status ?? null),
      },
    };
  };
}

function musclesOf(
  log: TrainingLog,
  period: StatsPeriod,
  buckets: readonly DaySpan[],
  aim: TrainingAim,
) {
  const recovery = new Map(
    muscleRecovery(log.workouts, log.infoOf, log.now).map((entry) => [entry.muscle, entry]),
  );
  const work = muscleWork(log.workouts, log.infoOf, log.calendar);
  const recentOf = recentLoads(log, work, aim);
  const whole = wholeWeeksOf(period, log.calendar, log.today);
  const loadOf = muscleLoads(
    whole === null ? [] : work.filter((entry) => isWithin(entry.day, whole)),
    whole?.weeks ?? 0,
    aim,
  );
  return musclesOverTime(work, period, buckets, log.today).map((entry) => {
    const { freshness = 1, isReady = true, readyAt = null } = recovery.get(entry.muscle) ?? {};
    return {
      ...entry,
      recovery: { freshness, isReady, readyAt },
      gradedAs: gradedAs(entry.muscle),
      range: weeklyRange(entry.muscle, aim),
      load: loadOf(entry.muscle),
      ...recentOf(entry.muscle),
    };
  });
}

/** How the parts of the body stand right now, and the lifter's day each is ready on. */
export function recoveryView({ workouts, infoOf, now, calendar }: TrainingLog) {
  const recovery = muscleRecovery(workouts, infoOf, now);
  const withDay = <T extends { readyAt: Parameters<typeof localDay>[0] | null }>(entry: T) => ({
    ...entry,
    readyOn: entry.readyAt === null ? null : localDay(entry.readyAt, calendar),
  });
  return {
    parts: partRecovery(recovery).map(withDay),
    tired: recovery
      .filter(({ isReady }) => !isReady)
      .sort((a, b) => a.freshness - b.freshness)
      .map(({ muscle, freshness, readyAt }) => withDay({ muscle, freshness, readyAt })),
  };
}

export async function musclesView(
  deps: ProgressDeps,
  trx: UserTransaction,
  log: TrainingLog,
  query: MusclesQuery,
) {
  const period = periodOfMuscles(log, query);
  const buckets = bucketsOf(period, query.by, log.calendar);
  const plan = await planFacts(deps, trx, log, []);
  const volumes = volumesOf(log);
  const run = await deps.activeRun(trx, log.today, log.calendar);
  const aim = await aimOfLifter(deps, trx);
  const muscles = musclesOf(log, period, buckets, aim);
  return {
    period,
    buckets,
    aim,
    muscles,
    regions: regionSplit(muscles),
    plan: planComparison(plan.programWeeks, volumes, log.workouts, log.infoOf, period),
    run:
      run === null
        ? null
        : {
            ...run,
            muscles: runningWeek(
              { programId: run.programId, cycle: run.cycle, weekNumber: run.week },
              volumes,
              log.workouts,
              log.infoOf,
            ),
          },
  };
}

export async function muscleView(
  deps: ProgressDeps,
  trx: UserTransaction,
  log: TrainingLog,
  muscle: string,
  query: MusclesQuery,
) {
  const aim = await aimOfLifter(deps, trx);
  const period = periodOfMuscles(log, query);
  const buckets = bucketsOf(period, query.by, log.calendar);
  const work = muscleWork(log.workouts, log.infoOf, log.calendar);
  const own = musclesOf(log, period, buckets, aim).find((entry) => entry.muscle === muscle);
  if (own === undefined) return null;
  const from = (key: 'exerciseId' | 'workoutId') =>
    muscleSources(work, muscle, period, buckets, key);
  const names = namesOfWorkouts(log);
  const lifts = muscleProgress(
    log.workouts,
    log.infoOf,
    progressWindow(log.now),
    log.documents,
  ).find((entry) => entry.muscle === muscle);
  return {
    period,
    buckets,
    aim,
    ...own,
    lifts: (lifts?.lifts ?? []).map((lift) => named(log, lift)),
    exercises: from('exerciseId').map(({ id, ...source }) => ({
      exerciseId: id,
      exerciseName: nameOf(log, id),
      isPrimary: primaryReach(log.infoOf(id)?.primaryMuscles ?? []).has(muscle),
      ...source,
    })),
    workouts: from('workoutId')
      .sort((a: MuscleSource, b: MuscleSource) => (a.lastAt < b.lastAt ? 1 : -1))
      .map(({ id, sets, lastAt }) => ({
        workoutId: id,
        name: names.get(id) ?? null,
        startedAt: lastAt,
        sets,
      })),
  };
}
