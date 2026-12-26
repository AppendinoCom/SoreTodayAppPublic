import {
  deletedRow,
  liveRow,
  writeMoment,
  writeThrough,
  type RowWriter,
} from '../../db/row-writer.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import { dayBeginsAt, type LifterCalendar } from '../../engine/calendar/lifter-calendar.js';
import { adjustsTraining } from '../../engine/generator/smart-settings.js';
import { isRecord, type JsonRecord } from '../../engine/plan/program-day.js';
import { addDays } from '../../engine/plan/week-plan.js';
import {
  CHOICES,
  dayAnswerOf,
  dayLevelOf,
  dayOffer,
  type DayLevel,
  type OfferKind,
} from '../../engine/wellness/readiness-offer.js';
import { readinessPlanKey, type ReadinessChoice } from '../../engine/wellness/readiness-plan.js';
import { ROW_DATA } from '../../model/rows.js';
import { ApiError } from '../../plugins/api-error.js';
import { previewEased } from './readiness-start.js';
import type { ReadinessRepository, StoredAnswer } from './readiness.repository.js';
import type { ReadinessToday } from './readiness.schemas.js';

/** How many days of answers are kept, as in the app. */
const DAYS_KEPT = 31;

/** A session still to do today. */
export interface Session {
  name: string | null;
  item_id: string | null;
}

/** What the rest of the day holds, and how a session of it goes to tomorrow. */
export interface TodaysPlan {
  today: string;
  calendar: LifterCalendar;
  lifting: Session | null;
  cardio: Session | null;
  moveToTomorrow(userId: string, session: Session): Promise<boolean>;
}

export interface ReadinessDeps {
  scope: UserScope;
  writer: RowWriter;
  now: () => Date;
  repository: ReadinessRepository;
  /** Whether a coach manages the lifter's plan: then its days stay where the coach put them. */
  isManaged: (userId: string) => Promise<boolean>;
  settings: (trx: UserTransaction) => Promise<ReadonlyMap<string, unknown>>;
  planned: (trx: UserTransaction, today: string | undefined) => Promise<TodaysPlan>;
  moveBack: (
    trx: UserTransaction,
    userId: string,
    move: { today: string; itemId: string | null },
  ) => Promise<void>;
}

/** Which day it is for the lifter, and whether they are about to put a Smart workout together. */
export interface Asked {
  today?: string | undefined;
  /** Lifting is about to start even with none planned, so the offer is the lifting one. */
  smart?: boolean | undefined;
}

export interface ReadinessService {
  /** What the day's Readiness asks of the plan, and what the lifter answered. */
  today(userId: string, asked: Asked): Promise<ReadinessToday>;
  /** Answers it; null takes the answer back, and with it the move it made. */
  answer(userId: string, choice: ReadinessChoice | null, asked: Asked): Promise<ReadinessToday>;
  /** What a workout of `slots` would be made of if it started now; null as planned. */
  eased(userId: string, slots: readonly JsonRecord[]): Promise<JsonRecord[] | null>;
}

/** Everything an answer is given in. */
interface Day {
  plan: TodaysPlan;
  level: DayLevel;
  scores: Record<string, unknown> | null;
  answers: StoredAnswer[];
  stored: StoredAnswer | undefined;
  choices: ReadinessChoice[];
  kind: OfferKind | null;
  view: ReadinessToday;
}

/** The buttons of the offer: *Move it* only with something to move that is the lifter's to move. */
function choicesOf(kind: OfferKind, plan: TodaysPlan, asked: Asked, isManaged: boolean) {
  const canMove = !isManaged && (asked.smart !== true || plan.lifting !== null);
  return CHOICES[kind].filter((choice) => canMove || choice !== 'move');
}

async function readDay(
  deps: ReadinessDeps,
  trx: UserTransaction,
  asked: Asked,
  isManaged: boolean,
): Promise<Day> {
  const { repository } = deps;
  const plan = await deps.planned(trx, asked.today);
  const { today, calendar, lifting, cardio } = plan;
  const scores = await repository.snapshot(trx, today);
  const level = dayLevelOf(scores);
  const answers = await repository.answers(trx);
  const stored = answers.find(({ day }) => day === today);
  const answer = dayAnswerOf(stored?.value);
  const workouts = await repository.workoutsSince(trx, dayBeginsAt(today, calendar));
  const started = workouts.length > 0;
  const { offer, stands, canChange } = dayOffer({
    ...{ ...level, started, answer },
    planned: { lifting: asked.smart === true || lifting !== null, cardio: cardio !== null },
    adjusts: adjustsTraining(await deps.settings(trx)),
  });
  const choices = offer === null ? [] : choicesOf(offer, plan, asked, isManaged);
  return {
    ...{ plan, level, scores, answers, stored, choices, kind: offer },
    view: {
      day: today,
      offer: offer === null ? null : { kind: offer, confidence: level.confidence, choices },
      answer:
        answer === null || !stands
          ? null
          : { choice: answer.choice, auto: answer.auto, cardio_only: answer.cardioOnly },
      can_change: canChange,
      has_started: started,
      ...{ lifting, cardio },
    },
  };
}

/** The answers too old to keep. */
function staleRows({ answers, plan }: Day, at: ReturnType<typeof writeMoment>) {
  const from = addDays(plan.today, 1 - DAYS_KEPT);
  return answers
    .filter(({ day, value }) => day < from && value !== null)
    .map(({ day }) => deletedRow('settings', readinessPlanKey(day), at));
}

async function takeBack(
  deps: ReadinessDeps,
  trx: UserTransaction,
  userId: string,
  { stored, plan }: Day,
): Promise<void> {
  if (stored === undefined || stored.value === null) return;
  const at = writeMoment(deps.now, stored.updatedAt);
  const { choice, moved } = isRecord(stored.value) ? stored.value : {};
  await writeThrough(deps.writer, trx, userId, [
    deletedRow('settings', readinessPlanKey(plan.today), at),
  ]);
  if (choice !== 'move') return;
  const itemId = isRecord(moved) && typeof moved['item'] === 'string' ? moved['item'] : null;
  await deps.moveBack(trx, userId, { today: plan.today, itemId });
}

async function move(day: Day, userId: string): Promise<Record<string, unknown>> {
  const session = day.plan.lifting ?? day.plan.cardio;
  if (session === null || !(await day.plan.moveToTomorrow(userId, session)))
    throw new ApiError(409, 'move_not_allowed', 'This day can’t be moved to tomorrow');
  // Which item it was, for taking the move back; the app leaves what it does not know alone.
  return session.item_id === null ? {} : { moved: { item: session.item_id } };
}

async function give(
  deps: ReadinessDeps,
  trx: UserTransaction,
  userId: string,
  day: Day,
  choice: ReadinessChoice,
): Promise<void> {
  const { level, scores, choices, kind, stored, answers, plan } = day;
  if (!choices.includes(choice))
    throw new ApiError(409, 'not_offered', 'Readiness does not offer this today');
  const moved = choice === 'move' ? await move(day, userId) : {};
  const at = writeMoment(deps.now, ...answers.map(({ updatedAt }) => updatedAt));
  const { readiness, readinessBand } = scores ?? {};
  const value = {
    ...{ level: level.level, choice },
    ...(level.restFirst && { restFirst: true }),
    ...(kind === 'cardio' && { cardioOnly: true }),
    ...{ band: readinessBand, score: readiness, confidence: level.confidence },
    ...{ auto: false, at },
    ...moved,
  };
  const key = readinessPlanKey(plan.today);
  await writeThrough(deps.writer, trx, userId, [
    ...staleRows({ ...day, answers: answers.filter((each) => each !== stored) }, at),
    liveRow('settings', key, at, ROW_DATA.settings.parse({ value })),
  ]);
}

export function createReadinessService(deps: ReadinessDeps): ReadinessService {
  const { scope } = deps;
  return {
    async today(userId, asked) {
      const isManaged = await deps.isManaged(userId);
      return scope(userId, async (trx) => (await readDay(deps, trx, asked, isManaged)).view);
    },
    async answer(userId, choice, asked) {
      const isManaged = await deps.isManaged(userId);
      return scope(userId, async (trx) => {
        const day = await readDay(deps, trx, asked, isManaged);
        if (day.view.has_started)
          throw new ApiError(409, 'day_started', 'A workout of today has started');
        if (choice === null) await takeBack(deps, trx, userId, day);
        else await give(deps, trx, userId, day, choice);
        return (await readDay(deps, trx, asked, isManaged)).view;
      });
    },
    eased: (userId, slots) => scope(userId, (trx) => previewEased(deps, trx, slots)),
  };
}
