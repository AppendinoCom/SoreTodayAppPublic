import { readLifterCalendar } from '../../db/lifter-calendar.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import {
  localDay,
  localWeekStart,
  type LifterCalendar,
} from '../../engine/calendar/lifter-calendar.js';
import {
  cardioActivities,
  type CardioActivity,
  type ExerciseKind,
} from '../../engine/cardio/log.js';
import type { ModalityId } from '../../engine/cardio/modality.js';
import { fulfils, type PlannedActivity } from '../../engine/cardio/planned.js';
import { cardioMinutesOf } from '../../engine/cardio/planned-item.js';
import { cardioWeeks } from '../../engine/cardio/stats.js';
import {
  nextSession,
  weekCardioTarget,
  weeklyMix,
  weekProgress,
} from '../../engine/cardio/week.js';
import { addDays } from '../../engine/plan/week-plan.js';
import type { WeekKind } from '../../engine/plan/week-kind.js';
import { isRecord, type JsonRecord } from '../../engine/plan/program-day.js';
import type { CardioRepository } from './cardio.repository.js';
import type { WeekView } from './cardio.schemas.js';
import { readCardioSettings } from './cardio-settings.js';

/** An item of the weekly plan as far as its cardio counts. */
export interface PlannedItem {
  day: string;
  kind: string;
  document: unknown;
}

export interface CardioWeekService {
  /** The week of a day: the target, what is done, planned and left of it. */
  week(userId: string, day: string): Promise<WeekView>;
}

export interface CardioWeekDeps {
  scope: UserScope;
  repository: CardioRepository;
  /** What the exercises of the log are, the lifter's over the library's. */
  kinds(trx: UserTransaction, ids: readonly string[]): Promise<Map<string, ExerciseKind>>;
  /** The weekly plan from `from` to `to`, series laid out. */
  plannedBetween(userId: string, from: string, to: string): Promise<PlannedItem[]>;
  /** The kind of the week the active program run is in; normal without one. */
  weekKind(trx: UserTransaction): Promise<WeekKind>;
}

async function activitiesOf(
  { repository, kinds }: CardioWeekDeps,
  trx: UserTransaction,
): Promise<CardioActivity[]> {
  const log = await repository.log(trx);
  const known = await kinds(trx, [...new Set(log.map((entry) => entry.exerciseId))]);
  return cardioActivities(log, (id) => known.get(id));
}

const recordOf = (value: unknown): JsonRecord => (isRecord(value) ? value : {});

/** The minutes of cardio a planned item stands for; 0 for lifting and rest. */
const minutesOf = (item: PlannedItem): number =>
  item.kind === 'cardio' ? cardioMinutesOf(recordOf(item.document)) : 0;

/** Whether an item is over: skipped, marked done, or cardio of its kind was done on its day. */
function isOver(item: PlannedItem, done: ReadonlyMap<string, ReadonlySet<ModalityId>>): boolean {
  const document = recordOf(item.document);
  const activity = recordOf(document['activity']);
  if (activity['skipped'] === true || activity['done'] === true) return true;
  const onDay = done.get(item.day);
  if (onDay === undefined) return false;
  const { type } = activity as unknown as PlannedActivity;
  return typeof type === 'string' && item.kind === 'cardio' ? fulfils(type, onDay) : true;
}

function doneByDay(
  activities: readonly CardioActivity[],
  calendar: LifterCalendar,
): Map<string, Set<ModalityId>> {
  const days = new Map<string, Set<ModalityId>>();
  for (const { at, modality } of activities) {
    const day = localDay(at, calendar);
    days.set(day, (days.get(day) ?? new Set()).add(modality));
  }
  return days;
}

async function weekOf(deps: CardioWeekDeps, userId: string, day: string): Promise<WeekView> {
  const { scope, repository } = deps;
  const facts = await scope(userId, async (trx) => ({
    calendar: await readLifterCalendar(trx),
    settings: await readCardioSettings(repository, trx),
    history: await activitiesOf(deps, trx),
    weekKind: await deps.weekKind(trx),
  }));
  const { calendar, history, weekKind } = facts;
  const { prefs, goal } = facts.settings;
  const start = localWeekStart(day, calendar);
  const items = await deps.plannedBetween(userId, day, addDays(start, 6));
  const done = doneByDay(history, calendar);
  const planned = items
    .filter((item) => !isOver(item, done))
    .reduce((sum, item) => sum + minutesOf(item), 0);
  const mix = weeklyMix({ prefs, goal, history, today: day, calendar });
  const progress = weekProgress(history, day, calendar);
  const target = weekCardioTarget(prefs, weekKind);
  const left = Math.max(0, (target ?? 0) - progress.minutesDone - planned);
  return {
    week_start: start,
    target_minutes: target,
    is_deload: weekKind === 'deload',
    done_minutes: progress.minutesDone,
    done_meters: progress.metersDone,
    planned_minutes: planned,
    left_minutes: left,
    after_lifting_minutes: mix.afterLiftingMinutes,
    easy_sessions: mix.easy,
    hard_sessions: mix.hard,
    easy_done: progress.easyDone,
    hard_done: progress.hardDone,
    is_easy_start: mix.isEasyStart,
    weeks_in_a_row: mix.weeksBefore,
    zone_seconds: cardioWeeks(history, calendar, [start])[0]?.zoneSeconds ?? [0, 0, 0, 0, 0],
    suggestion: nextSession(prefs, mix, progress, left),
  };
}

export function createCardioWeekService(deps: CardioWeekDeps): CardioWeekService {
  return {
    week: (userId, day) => weekOf(deps, userId, day),
  };
}
