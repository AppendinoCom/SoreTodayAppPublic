import { readLifterCalendar } from '../../db/lifter-calendar.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import {
  dayBeginsAt,
  localDay,
  type LifterCalendar,
} from '../../engine/calendar/lifter-calendar.js';
import {
  countsAsActivity,
  dayOfWorkout,
  type ExerciseInfo,
  type InfoOf,
  type LogWorkout,
  type Programs,
} from '../../engine/stats/log.js';
import type { WeighIn } from '../../engine/stats/body-weight.js';
import { periodOf, type StatsPeriod } from '../../engine/stats/period.js';
import { exercisesOfPlan, planVolume } from '../../engine/stats/plan-volume.js';
import type { PlanVolumes } from '../../engine/stats/muscle-plan.js';
import { programWeeks, type RunProgram } from '../../engine/stats/program-weeks.js';
import { recordEvents, sessionsByWorkout, type RecordEvent } from '../../engine/stats/records.js';
import type { ProgressWindow } from '../../engine/stats/strength-trend.js';
import {
  workoutFacts,
  type PlanFacts,
  type PlannedDay,
  type WorkoutFacts,
} from '../../engine/stats/training-series.js';
import { isRecord } from '../../engine/plan/program-day.js';
import type { TrainingLogRepository } from './training-log.repository.js';

/** The lifter's whole log, read once per request, with what the statistics ask of it. */

/** Names, muscles and kind of exercises, the lifter's over the library's. */
export type ExerciseInfos = (
  trx: UserTransaction,
  ids: readonly string[],
) => Promise<
  Map<
    string,
    {
      name: string;
      primary_muscles: string[];
      secondary_muscles: string[];
      library_id: string | null;
      input_mode: string | null;
    }
  >
>;

/** A session of the weekly plan as the adherence reads it. */
export interface PlannedItem {
  day: string;
  kind: string;
  document: Record<string, unknown>;
}

/** The active program run and the week the lifter is in. */
export interface ActiveRunView {
  programId: string;
  programName: string;
  cycle: number;
  week: number;
  weeks: number | null;
  paused: boolean;
}

export interface ProgressDeps {
  scope: UserScope;
  repository: TrainingLogRepository;
  infos: ExerciseInfos;
  /** The whole log of the body weight, one weigh-in a day. */
  weighIns(trx: UserTransaction): Promise<WeighIn[]>;
  /** The weekly plan from `from` to `to`, series laid out. */
  plannedBetween(userId: string, from: string, to: string): Promise<PlannedItem[]>;
  activeRun(
    trx: UserTransaction,
    today: string,
    calendar: LifterCalendar,
  ): Promise<ActiveRunView | null>;
  now: () => Date;
}

export interface TrainingLog {
  calendar: LifterCalendar;
  now: Date;
  today: string;
  /** The first day of the log; null for an empty one. */
  firstDay: string | null;
  workouts: LogWorkout[];
  infoOf: InfoOf;
  programs: ReadonlyMap<string, RunProgram>;
  documents: Programs;
  events: RecordEvent[];
  facts: WorkoutFacts[];
  dayOf: (moment: string) => string;
}

const infoOfEntry = (
  entry: Awaited<ReturnType<ExerciseInfos>> extends Map<string, infer Entry> ? Entry : never,
): ExerciseInfo => ({
  name: entry.name,
  primaryMuscles: entry.primary_muscles,
  secondaryMuscles: entry.secondary_muscles,
  libraryId: entry.library_id,
  inputMode: entry.input_mode,
});

const exerciseIdsOf = (workouts: readonly LogWorkout[], programs: Iterable<RunProgram>) => [
  ...new Set([
    ...workouts.flatMap((workout) => workout.exercises.map((exercise) => exercise.exerciseId)),
    ...[...programs].flatMap(({ document }) =>
      isRecord(document) ? exercisesOfPlan(document) : [],
    ),
  ]),
];

function recordsOfLog(workouts: readonly LogWorkout[], infoOf: InfoOf): RecordEvent[] {
  const entries = workouts.flatMap(({ id, startedAt, exercises }) =>
    exercises
      .filter((exercise) => exercise.sets.length > 0)
      .map(({ exerciseId, sets }) => ({ workoutId: id, startedAt, exerciseId, sets })),
  );
  const byDistance = new Set(
    entries
      .map((entry) => entry.exerciseId)
      .filter((exerciseId) => infoOf(exerciseId)?.inputMode === 'distance'),
  );
  return recordEvents(sessionsByWorkout(entries), byDistance);
}

/** `day` stands for today when given: the log is then read as it stood at the end of that day. */
export async function readLog(
  deps: ProgressDeps,
  trx: UserTransaction,
  day?: string,
): Promise<TrainingLog> {
  const calendar = await readLifterCalendar(trx);
  const clock = deps.now();
  const today = day ?? localDay(clock, calendar);
  const now =
    today === localDay(clock, calendar)
      ? clock
      : new Date(Date.parse(dayBeginsAt(today, calendar)) + 86_400_000 - 1);
  const all = await deps.repository.workouts(trx);
  const workouts = all.filter((workout) => Date.parse(workout.startedAt) <= now.getTime());
  const programs = await deps.repository.programs(trx);
  const used = new Set(workouts.flatMap(({ position }) => position?.programId ?? []));
  const known = await deps.infos(
    trx,
    exerciseIdsOf(
      workouts,
      [...programs.values()].filter((program) => used.has(program.id)),
    ),
  );
  const infos = new Map([...known].map(([id, entry]) => [id, infoOfEntry(entry)]));
  const infoOf: InfoOf = (id) => infos.get(id);
  const events = recordsOfLog(workouts, infoOf);
  const recordsPerWorkout = new Map<string, number>();
  for (const { workoutId } of events)
    recordsPerWorkout.set(workoutId, (recordsPerWorkout.get(workoutId) ?? 0) + 1);
  const first = workouts.find(countsAsActivity);
  return {
    calendar,
    now,
    today,
    firstDay: first === undefined ? null : dayOfWorkout(first, calendar),
    workouts,
    infoOf,
    programs,
    documents: new Map([...programs].map(([id, program]) => [id, program.document])),
    events,
    facts: workoutFacts(workouts, recordsPerWorkout, calendar),
    dayOf: (moment) => localDay(moment, calendar),
  };
}

export const periodOfLog = (log: TrainingLog, weeks: number | null): StatsPeriod =>
  periodOf(weeks, log.today, log.firstDay, log.calendar);

/** The halves of a period, for how lifts moved within it. */
export function windowOf(log: TrainingLog, period: StatsPeriod): ProgressWindow {
  const from = Date.parse(dayBeginsAt(period.from, log.calendar));
  const to = log.now.getTime();
  return { from, middle: from + (to - from) / 2, to };
}

/** What each program trained asks for each week, by the program's id. */
export function volumesOf(log: TrainingLog): PlanVolumes {
  const used = new Set(log.workouts.flatMap(({ position }) => position?.programId ?? []));
  return new Map(
    [...log.programs.values()]
      .filter(({ id }) => used.has(id))
      .map(({ id, document }) => [
        id,
        isRecord(document)
          ? planVolume(document, (exerciseId) => {
              const info = log.infoOf(exerciseId);
              return {
                primary: [...(info?.primaryMuscles ?? [])],
                secondary: [...(info?.secondaryMuscles ?? [])],
              };
            })
          : [],
      ]),
  );
}

/**
 * Whether a session of the weekly plan counts for the adherence: training that is due (the day of
 * today only once it is done) and no day of a program, which its program weeks already count.
 */
function plannedDay(item: PlannedItem, log: TrainingLog, trained: Set<string>): PlannedDay[] {
  const { activity, strength, workoutId } = item.document;
  if (item.kind === 'rest' || (isRecord(strength) && strength['source'] === 'program')) return [];
  const isDone =
    (isRecord(activity) && activity['done'] === true) ||
    typeof workoutId === 'string' ||
    trained.has(item.day);
  return item.day < log.today || (item.day === log.today && isDone)
    ? [{ day: item.day, isDone }]
    : [];
}

export async function planFacts(
  deps: ProgressDeps,
  trx: UserTransaction,
  log: TrainingLog,
  planned: readonly PlannedItem[],
): Promise<PlanFacts> {
  const trained = new Set(
    log.workouts
      .filter((workout) => workout.completedAt !== null)
      .map((workout) => dayOfWorkout(workout, log.calendar)),
  );
  return {
    programWeeks: programWeeks(
      log.workouts,
      log.programs,
      await deps.repository.skippedDays(trx),
      log.calendar,
    ),
    sessions: planned.flatMap((item) => plannedDay(item, log, trained)),
  };
}
