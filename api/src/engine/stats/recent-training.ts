import { summarizeSession } from './exercise-history.js';
import {
  recordCount,
  recordsByWorkout,
  sessionsByWorkout,
  type RecordKind,
  type RecordSession,
} from './records.js';
import { isWorkSet } from './sets.js';

/** One exercise's records of one workout, with the top set of the exercise that day. */
export interface NewRecord {
  exerciseId: string;
  workoutId: string;
  startedAt: string;
  kinds: RecordKind[];
  topWeight: number | null;
  topReps: number | null;
  meters: number | null;
  seconds: number | null;
}

/** What the lifter did in a span of days: the numbers of a "last 7 days" summary. */
export interface RecentTraining {
  /** Workouts started in the span with at least one work set. */
  workouts: number;
  /** Work sets of those workouts (warm-ups and empty sets do not count). */
  workSets: number;
  /** Records those workouts set, one per exercise and kind, as the history counts them. */
  records: number;
  /** The newest records of the log up to the end of the span, the latest first. */
  latestRecords: NewRecord[];
}

const time = (moment: string) => Date.parse(moment);
const byText = (a: string, b: string) => (a < b ? -1 : a > b ? 1 : 0);

/** The latest first; those of one moment in the order of their ids, the same every time. */
const newestFirst = (a: NewRecord, b: NewRecord): number =>
  time(b.startedAt) - time(a.startedAt) ||
  byText(a.workoutId, b.workoutId) ||
  byText(a.exerciseId, b.exerciseId);

function newRecordOf(session: RecordSession, kinds: ReadonlySet<RecordKind>): NewRecord {
  const { topWeight, topReps, meters, seconds } = summarizeSession(session);
  const { exerciseId, workoutId, startedAt } = session;
  return {
    exerciseId,
    workoutId,
    startedAt,
    kinds: [...kinds],
    topWeight,
    topReps,
    meters,
    seconds,
  };
}

/**
 * The summary of `[from, to)` (UTC moments) from the lifter's whole log up to `to`: what came
 * before the span decides which sets are records. At most `latest` records are listed.
 */
export function recentTraining(
  log: readonly RecordSession[],
  from: string,
  to: string,
  latest = 5,
): RecentTraining {
  const sessions = sessionsByWorkout(log.filter((entry) => time(entry.startedAt) < time(to)));
  const inSpan = sessions.filter((session) => time(session.startedAt) >= time(from));
  const trained = inSpan.filter((session) => session.sets.some(isWorkSet));
  const spanIds = new Set(inSpan.map((session) => session.workoutId));
  const records = recordsByWorkout(sessions);
  return {
    workouts: new Set(trained.map((session) => session.workoutId)).size,
    workSets: trained.reduce((sum, session) => sum + session.sets.filter(isWorkSet).length, 0),
    records: recordCount(new Map([...records].filter(([workoutId]) => spanIds.has(workoutId)))),
    latestRecords: sessions
      .flatMap((session) => {
        const kinds = records.get(session.workoutId)?.get(session.exerciseId);
        return kinds === undefined ? [] : [newRecordOf(session, kinds)];
      })
      .sort(newestFirst)
      .slice(0, latest),
  };
}
