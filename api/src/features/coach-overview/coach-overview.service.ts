import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import {
  clientOverview,
  plannedStatus,
  type ClientEvent,
  type ClientOverview,
  type OverviewPlanned,
  type OverviewRun,
  type OverviewWorkout,
} from '../../engine/coaching/client-overview.js';
import { readLifterCalendar } from '../../db/lifter-calendar.js';
import {
  dayBeginsAt,
  localDay,
  localWeekStart,
  UTC_CALENDAR,
  type LifterCalendar,
} from '../../engine/calendar/lifter-calendar.js';
import { addDays } from '../../engine/plan/week-plan.js';
import type { ItemStatus } from '../../engine/week-planner/progress.js';
import { recordsByWorkout, sessionsByWorkout } from '../../engine/stats/records.js';
import type { flat } from '../../model/resources.js';
import type { CoachOverviewRepository, WorkoutFacts } from './coach-overview.repository.js';

// The shapes this feature takes from others; the composition root wires them in.
type PlannedSessionView = ReturnType<typeof flat<'planned_sessions'>>;
type DayNoteView = ReturnType<typeof flat<'day_notes'>>;

interface PersonView {
  user_id: string;
  member_id: string;
  display_name: string | null;
}

/** An event about a client to file as a notification of their coach (`coaching`). */
export interface ClientEventNotice {
  kind: 'workout_finished' | 'planned_missed';
  /** Names the event; the same key is filed once. */
  key: string;
  at: string;
  payload: Record<string, unknown>;
}

/** How far back the feed and the coach's notifications look. */
export const FEED_DAYS = 14;

export interface CoachedClient extends PersonView {
  relationship_id: string;
  /** When the link became active. */
  since: string;
}

export interface ClientSummary extends ClientOverview {
  client: CoachedClient;
}

export interface CoachOverview {
  today: string;
  weekStart: string;
  clients: ClientSummary[];
  feed: (ClientEvent & { client: CoachedClient })[];
}

/** A client's days from `from` to `to`: workouts trained, sessions planned, the coach's notes. */
export interface ClientCalendar {
  from: string;
  to: string;
  workouts: { id: string; title: string; day: string; started_at: string; finished: boolean }[];
  planned: (PlannedSessionView & { status: ItemStatus })[];
  notes: DayNoteView[];
}

export interface CoachOverviewDeps {
  scope: UserScope;
  repository: CoachOverviewRepository;
  now: () => Date;
  activeClients: (coachId: string) => Promise<CoachedClient[]>;
  plannedBetween: (clientId: string, from: string, to: string) => Promise<PlannedSessionView[]>;
  recordEvents: (coachId: string, events: readonly ClientEventNotice[]) => Promise<void>;
  notesBetween: (clientId: string, from: string, to: string) => Promise<DayNoteView[]>;
  /** The client's active run since `since`, read inside their own transaction. */
  runOf: (
    trx: UserTransaction,
    today: string,
    calendar: LifterCalendar,
    since: string,
  ) => Promise<OverviewRun | null>;
}

export interface CoachOverviewService {
  /** Every client of the coach with their week, and what happened lately; files new events. */
  overview(coachId: string): Promise<CoachOverview>;
  /** One client's summary, or null when the coach has no active link with them. */
  client(coachId: string, clientId: string): Promise<ClientSummary | null>;
  /** Files new events of the coach's clients as notifications. */
  refreshNotifications(coachId: string): Promise<void>;
  /** A client's calendar; null when the coach has no active link with them. */
  calendar(
    coachId: string,
    clientId: string,
    from: string,
    to: string,
  ): Promise<ClientCalendar | null>;
}

function titleOf(workout: WorkoutFacts, dayNames: ReadonlyMap<string, string>): string {
  if (workout.name !== null && workout.name.trim() !== '') return workout.name;
  const day = dayNames.get(`${workout.programId ?? ''}/${workout.dayId ?? ''}`);
  return day ?? 'Workout';
}

const plannedOf = (item: PlannedSessionView): OverviewPlanned => ({
  id: item.id,
  day: item.day,
  kind: item.kind,
  title: typeof item.document.title === 'string' ? item.document.title : null,
  workoutId: typeof item.document.workoutId === 'string' ? item.document.workoutId : null,
  done: item.document.activity?.done === true,
  skipped: item.document.activity?.skipped === true,
});

async function workoutsWithRecords(
  repository: CoachOverviewRepository,
  trx: UserTransaction,
  since: string,
): Promise<OverviewWorkout[]> {
  const recent = await repository.workoutsSince(trx, since);
  const last = await repository.lastFinished(trx);
  const all = last !== null && !recent.some((w) => w.id === last.id) ? [...recent, last] : recent;
  const exerciseIds = await repository.exercisesOf(
    trx,
    recent.map((w) => w.id),
  );
  const records = recordsByWorkout(
    sessionsByWorkout(await repository.exerciseLog(trx, exerciseIds)),
  );
  const programIds = [...new Set(all.flatMap((w) => (w.programId ? [w.programId] : [])))];
  const dayNames = await repository.dayNames(trx, programIds);
  return all.map((w) => ({
    id: w.id,
    title: titleOf(w, dayNames),
    startedAt: w.startedAt,
    completedAt: w.completedAt,
    records: [...(records.get(w.id)?.values() ?? [])].reduce((sum, kinds) => sum + kinds.size, 0),
  }));
}

function noticesOf(summary: ClientSummary): ClientEventNotice[] {
  const { client } = summary;
  const who = {
    client_user_id: client.user_id,
    client_member_id: client.member_id,
    client_display_name: client.display_name,
  };
  return summary.events
    .filter((event) => event.at >= client.since)
    .flatMap((event) => (event.kind === 'day_skipped' ? [] : [event]))
    .map((event) =>
      event.kind === 'workout_finished'
        ? {
            kind: event.kind,
            key: `workout:${client.user_id}:${event.workoutId}`,
            at: event.at,
            payload: {
              ...who,
              workout_id: event.workoutId,
              title: event.title,
              records: event.records,
            },
          }
        : {
            kind: event.kind,
            key: `missed:${client.user_id}:${event.plannedId}:${event.day}`,
            at: event.at,
            payload: { ...who, planned_id: event.plannedId, day: event.day, title: event.title },
          },
    );
}

/** The day the client is on, and their workouts started between two days, oldest first. */
function calendarWorkouts(deps: CoachOverviewDeps, clientId: string, from: string, to: string) {
  return deps.scope(clientId, async (trx) => {
    const calendar = await readLifterCalendar(trx);
    const rows = (await deps.repository.workoutsSince(trx, dayBeginsAt(from, calendar))).filter(
      (w) => localDay(w.startedAt, calendar) <= to,
    );
    const programIds = [...new Set(rows.flatMap((w) => (w.programId ? [w.programId] : [])))];
    const dayNames = await deps.repository.dayNames(trx, programIds);
    const workouts = rows.reverse().map((w) => ({
      id: w.id,
      title: titleOf(w, dayNames),
      day: localDay(w.startedAt, calendar),
      started_at: w.startedAt,
      finished: w.completedAt !== null,
    }));
    return { workouts, today: localDay(deps.now(), calendar) };
  });
}

/** What the days of the client hold, each planned session with how it stands. */
async function calendarOf(
  deps: CoachOverviewDeps,
  clientId: string,
  from: string,
  to: string,
): Promise<ClientCalendar> {
  const { workouts, today } = await calendarWorkouts(deps, clientId, from, to);
  const trainedDays = new Set(workouts.filter((w) => w.finished).map((w) => w.day));
  const planned = await deps.plannedBetween(clientId, from, to);
  return {
    ...{ from, to, workouts },
    planned: planned.map((item) => ({
      ...item,
      status: plannedStatus(plannedOf(item), { today, trainedDays }),
    })),
    notes: await deps.notesBetween(clientId, from, to),
  };
}

/** The client's days begin where their calendar says, not at UTC midnight. */
function datesOf(now: Date, calendar: LifterCalendar) {
  const today = localDay(now, calendar);
  const start = localWeekStart(today, calendar);
  const feedFrom = addDays(today, -(FEED_DAYS - 1));
  return { today, weekStart: start, feedFrom: feedFrom < start ? feedFrom : start };
}

async function summarizeClient(
  deps: CoachOverviewDeps,
  client: CoachedClient,
): Promise<ClientSummary> {
  const calendar = await deps.scope(client.user_id, readLifterCalendar);
  const { today, weekStart: start, feedFrom } = datesOf(deps.now(), calendar);
  const planned = (await deps.plannedBetween(client.user_id, feedFrom, addDays(start, 6))).map(
    plannedOf,
  );
  const { workouts, run } = await deps.scope(client.user_id, async (trx) => ({
    workouts: await workoutsWithRecords(deps.repository, trx, dayBeginsAt(feedFrom, calendar)),
    run: await deps.runOf(trx, today, calendar, dayBeginsAt(feedFrom, calendar)),
  }));
  const overview = clientOverview({
    today,
    weekStart: start,
    feedFrom,
    workouts,
    planned,
    run,
    calendar,
  });
  return { client, ...overview };
}

export function createCoachOverviewService(deps: CoachOverviewDeps): CoachOverviewService {
  const summarize = (client: CoachedClient) => summarizeClient(deps, client);
  const all = async (coachId: string) => {
    const clients = await deps.activeClients(coachId);
    const summaries: ClientSummary[] = [];
    for (const client of clients) summaries.push(await summarize(client));
    await deps.recordEvents(coachId, summaries.flatMap(noticesOf));
    return summaries;
  };
  return {
    async overview(coachId) {
      const summaries = await all(coachId);
      const { today, weekStart: monday } = datesOf(deps.now(), UTC_CALENDAR);
      const feed = summaries
        .flatMap((summary) => summary.events.map((event) => ({ ...event, client: summary.client })))
        .sort((a, b) => b.at.localeCompare(a.at))
        .slice(0, 50);
      return { today, weekStart: monday, clients: summaries, feed };
    },
    async client(coachId, clientId) {
      const client = (await deps.activeClients(coachId)).find((c) => c.user_id === clientId);
      return client === undefined ? null : summarize(client);
    },
    async refreshNotifications(coachId) {
      await all(coachId);
    },
    async calendar(coachId, clientId, from, to) {
      const known = (await deps.activeClients(coachId)).some((c) => c.user_id === clientId);
      return known ? calendarOf(deps, clientId, from, to) : null;
    },
  };
}
