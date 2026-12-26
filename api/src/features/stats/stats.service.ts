import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import {
  exerciseRecords,
  summarizeSession,
  type ExerciseRecords,
  type SessionSummary,
} from '../../engine/stats/exercise-history.js';
import type { JsonRecord } from '../../engine/plan/program-day.js';
import {
  exercisesOfPlan,
  planVolume,
  type PlanWeekVolume,
} from '../../engine/stats/plan-volume.js';
import { recentTraining, type RecentTraining } from '../../engine/stats/recent-training.js';
import { repRecords, type RepRecord } from '../../engine/stats/rep-records.js';
import {
  recordsSummary,
  sessionsOfLog,
  type ExerciseBests,
} from '../../engine/stats/records-summary.js';
import { weeklyCardio, type CardioWeek } from '../../engine/stats/weekly-cardio.js';
import { weeklyVolume, weekStartsUpTo, type WeekVolume } from '../../engine/stats/weekly-volume.js';
import { readLifterCalendar } from '../../db/lifter-calendar.js';
import {
  dayBeginsAt,
  localDay,
  localWeekStart,
  type LifterCalendar,
} from '../../engine/calendar/lifter-calendar.js';
import type { StatsRepository } from './stats.repository.js';

/** Names and muscles of exercises, the lifter's over the library's. */
export type ExerciseFacts = (
  trx: UserTransaction,
  ids: readonly string[],
) => Promise<Map<string, { name: string; primary_muscles: string[]; secondary_muscles: string[] }>>;

export interface ExerciseHistory {
  exercise: { id: string; name: string | null };
  records: ExerciseRecords;
  /** The heaviest weight for each number of reps, 1 to 12. */
  repRecords: RepRecord[];
  /** Latest first. */
  sessions: SessionSummary[];
  session_count: number;
}

export interface StatsService {
  history(userId: string, exerciseId: string, limit: number): Promise<ExerciseHistory>;
  /** The bests of every exercise the lifter has one at, the newest record first. */
  records(userId: string): Promise<{ exercises: (ExerciseBests & { name: string | null })[] }>;
  /**
   * `weeks` whole weeks of the lifter's calendar up to the one holding `day` (their today when
   * left out).
   */
  weeklyVolume(userId: string, weeks: number, day?: string): Promise<WeekVolume[]>;
  /** Cardio time and distance per exercise, over the same weeks as `weeklyVolume`. */
  weeklyCardio(userId: string, weeks: number, day?: string): Promise<CardioWeek[]>;
  /** What each week of a program document, saved or not, asks for. */
  planVolume(userId: string, document: JsonRecord): Promise<PlanWeekVolume[]>;
  /** The last `days` days of the lifter's calendar up to `day` (their today when left out). */
  recent(userId: string, days: number, day?: string): Promise<RecentSpan>;
}

/** A span of the lifter's calendar days, both ends included, and what was done in it. */
export interface RecentSpan {
  from: string;
  to: string;
  training: RecentTraining;
  names: Map<string, string>;
}

/** `[from, to)` of `weeks` whole weeks up to the one holding `day`, as UTC moments. */
function weekSpan(weeks: number, day: string, calendar: LifterCalendar): [string, string] {
  const end = addDays(localWeekStart(day, calendar), 7);
  return [dayBeginsAt(addDays(end, -7 * weeks), calendar), dayBeginsAt(end, calendar)];
}

function addDays(day: string, count: number): string {
  const date = new Date(`${day}T00:00:00Z`);
  date.setUTCDate(date.getUTCDate() + count);
  return date.toISOString().slice(0, 10);
}

async function readHistory(
  trx: UserTransaction,
  repository: StatsRepository,
  facts: ExerciseFacts,
  exerciseId: string,
  limit: number,
): Promise<ExerciseHistory> {
  const sessions = sessionsOfLog(await repository.exerciseLog(trx, exerciseId));
  const known = (await facts(trx, [exerciseId])).get(exerciseId);
  return {
    exercise: { id: exerciseId, name: known?.name ?? null },
    records: exerciseRecords(sessions),
    repRecords: repRecords(sessions),
    sessions: sessions.map(summarizeSession).reverse().slice(0, limit),
    session_count: sessions.length,
  };
}

async function readRecent(
  trx: UserTransaction,
  deps: { repository: StatsRepository; facts: ExerciseFacts; now: () => Date },
  days: number,
  day: string | undefined,
): Promise<RecentSpan> {
  const calendar = await readLifterCalendar(trx);
  const to = day ?? localDay(deps.now(), calendar);
  const from = addDays(to, 1 - days);
  const end = dayBeginsAt(addDays(to, 1), calendar);
  // Records are judged against everything before them, so the whole log is read.
  const log = await deps.repository.logBetween(trx, '1970-01-01T00:00:00Z', end);
  const training = recentTraining(log, dayBeginsAt(from, calendar), end);
  const known = await deps.facts(
    trx,
    training.latestRecords.map((record) => record.exerciseId),
  );
  return { from, to, training, names: new Map([...known].map(([id, { name }]) => [id, name])) };
}

async function readPlanVolume(
  trx: UserTransaction,
  facts: ExerciseFacts,
  document: JsonRecord,
): Promise<PlanWeekVolume[]> {
  const known = await facts(trx, exercisesOfPlan(document));
  return planVolume(document, (id) => ({
    primary: known.get(id)?.primary_muscles ?? [],
    secondary: known.get(id)?.secondary_muscles ?? [],
  }));
}

export function createStatsService(
  scope: UserScope,
  repository: StatsRepository,
  facts: ExerciseFacts,
  now: () => Date,
): StatsService {
  const logOfWeeks = async (trx: UserTransaction, weeks: number, day: string | undefined) => {
    const calendar = await readLifterCalendar(trx);
    const until = day ?? localDay(now(), calendar);
    const span = weekSpan(weeks, until, calendar);
    const every = weekStartsUpTo(localWeekStart(until, calendar), weeks);
    return { calendar, every, log: await repository.logBetween(trx, ...span) };
  };
  return {
    history: (userId, exerciseId, limit) =>
      scope(userId, (trx) => readHistory(trx, repository, facts, exerciseId, limit)),
    records: (userId) =>
      scope(userId, async (trx) => {
        const summary = recordsSummary(
          await repository.logBetween(trx, '1970-01-01T00:00:00Z', '9999-12-31T00:00:00Z'),
        );
        const known = await facts(
          trx,
          summary.map((s) => s.exerciseId),
        );
        return {
          exercises: summary.map((s) => ({ ...s, name: known.get(s.exerciseId)?.name ?? null })),
        };
      }),
    weeklyVolume: (userId, weeks, day) =>
      scope(userId, async (trx) => {
        const { calendar, every, log } = await logOfWeeks(trx, weeks, day);
        const known = await facts(trx, [...new Set(log.map((entry) => entry.exerciseId))]);
        return weeklyVolume(
          log.map((entry) => ({
            startedAt: entry.startedAt,
            primaryMuscles: known.get(entry.exerciseId)?.primary_muscles ?? [],
            secondaryMuscles: known.get(entry.exerciseId)?.secondary_muscles ?? [],
            sets: entry.sets,
          })),
          calendar,
          every,
        );
      }),
    planVolume: (userId, document) => scope(userId, (trx) => readPlanVolume(trx, facts, document)),
    recent: (userId, days, day) =>
      scope(userId, (trx) => readRecent(trx, { repository, facts, now }, days, day)),
    weeklyCardio: (userId, weeks, day) =>
      scope(userId, async (trx) => {
        const { calendar, every, log } = await logOfWeeks(trx, weeks, day);
        return weeklyCardio(log, calendar, every);
      }),
  };
}
