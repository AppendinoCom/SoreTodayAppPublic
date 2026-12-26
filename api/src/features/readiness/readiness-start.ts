import { readLifterCalendar } from '../../db/lifter-calendar.js';
import { liveRow, writeMoment, writeThrough, type RowWriter } from '../../db/row-writer.js';
import type { UserTransaction } from '../../db/user-scope.js';
import { dayBeginsAt, localDay } from '../../engine/calendar/lifter-calendar.js';
import { adjustsTraining } from '../../engine/generator/smart-settings.js';
import { isRecord, type JsonRecord } from '../../engine/plan/program-day.js';
import {
  easedWorkout,
  partsIn,
  shownEased,
  type EasedWorkout,
} from '../../engine/wellness/readiness-apply.js';
import {
  choiceOnItsOwn,
  dayAnswerOf,
  dayLevelOf,
  isUsedUp,
  type DayAnswer,
} from '../../engine/wellness/readiness-offer.js';
import { readinessPlanKey } from '../../engine/wellness/readiness-plan.js';
import { ROW_DATA } from '../../model/rows.js';
import type { ReadinessRepository, StoredAnswer } from './readiness.repository.js';

/**
 * What the day's Readiness changes in a workout that is starting; null for nothing. Reading it
 * takes it: the answer is marked applied, so it happens once, on whichever device it starts.
 */
export type EaseStart = (
  trx: UserTransaction,
  userId: string,
  workout: { id: string; startedAt: string; slots: readonly JsonRecord[] },
) => Promise<EasedWorkout | null>;

export interface EaseReadDeps {
  now: () => Date;
  repository: ReadinessRepository;
  settings: (trx: UserTransaction) => Promise<ReadonlyMap<string, unknown>>;
}

export interface EaseStartDeps extends EaseReadDeps {
  writer: RowWriter;
}

/** The answer *Apply changes: On its own* gives as the workout starts; null when the day asks. */
async function ownAnswer(
  { repository, settings, now }: EaseReadDeps,
  trx: UserTransaction,
  day: string,
  slots: readonly JsonRecord[],
): Promise<JsonRecord | null> {
  const stored = await settings(trx);
  const scores = await repository.snapshot(trx, day);
  const level = dayLevelOf(scores);
  const parts = partsIn(slots);
  const choice = choiceOnItsOwn(level, parts, {
    adjusts: adjustsTraining(stored),
    onItsOwn: stored.get('readinessApplies') === 'auto',
  });
  if (choice === null) return null;
  return {
    ...{ level: level.level, choice },
    ...(level.restFirst && { restFirst: true }),
    ...(!parts.lifting && { cardioOnly: true }),
    ...{ band: scores?.['readinessBand'], score: scores?.['readiness'] },
    ...{ confidence: level.confidence, auto: true, at: writeMoment(now) },
  };
}

/** What an answer changes in this workout; null when it waits for another one, or for none. */
function easedBy(answer: DayAnswer | null, slots: readonly JsonRecord[]): EasedWorkout | null {
  if (answer === null) return null;
  const { choice, band, score, cardioOnly } = answer;
  if (choice !== 'hold' && choice !== 'lighter') return null;
  // Easier cardio leaves a lifting workout as it is; the cardio still gets it later.
  if (cardioOnly && partsIn(slots).lifting) return null;
  // Without a plan there is nothing to make lighter: the day's next workout gets it.
  if (choice === 'lighter' && slots.length === 0) return null;
  return easedWorkout(slots, { level: choice, band, score, cardioOnly });
}

/** What the day's answer does to a workout, and the answer it comes from. */
interface Ease {
  eased: EasedWorkout;
  day: string;
  value: JsonRecord;
  stored: StoredAnswer | undefined;
}

/** What the answer of today changes in a workout of `slots` started at `startedAt`. */
async function readEase(
  deps: EaseReadDeps,
  trx: UserTransaction,
  { startedAt, slots }: { startedAt: string | Date; slots: readonly JsonRecord[] },
): Promise<Ease | null> {
  const { repository, now } = deps;
  const calendar = await readLifterCalendar(trx);
  const day = localDay(now(), calendar);
  if (localDay(startedAt, calendar) !== day) return null;
  const stored = (await repository.answers(trx)).find((each) => each.day === day);
  const given = stored === undefined || stored.value === null ? null : stored.value;
  const value = given ?? (await ownAnswer(deps, trx, day, slots));
  const answer = dayAnswerOf(value);
  const eased = easedBy(answer, slots);
  if (answer === null || eased === null) return null;
  const today = await repository.workoutsSince(trx, dayBeginsAt(day, calendar));
  if (isUsedUp(answer, new Set(today.map(({ id }) => id)))) return null;
  // An answer written over on another device may have lost that it was applied.
  if (today.some(({ isEased }) => isEased)) return null;
  return { eased, day, value: isRecord(value) ? value : {}, stored };
}

export const createEaseStart =
  (deps: EaseStartDeps): EaseStart =>
  async (trx, userId, workout) => {
    const ease = await readEase(deps, trx, workout);
    if (ease === null) return null;
    const { eased, day, value, stored } = ease;
    const at = writeMoment(deps.now, ...(stored === undefined ? [] : [stored.updatedAt]));
    const data = ROW_DATA.settings.parse({
      value: { ...value, applied: true, appliedTo: workout.id },
    });
    await writeThrough(deps.writer, trx, userId, [
      liveRow('settings', readinessPlanKey(day), at, data),
    ]);
    return eased;
  };

/**
 * The slots of a workout as they would be trained if it started now; null when today's Readiness
 * changes none of their sets. Takes no answer.
 */
export async function previewEased(
  deps: EaseReadDeps,
  trx: UserTransaction,
  slots: readonly JsonRecord[],
): Promise<JsonRecord[] | null> {
  const ease = await readEase(deps, trx, { startedAt: deps.now(), slots });
  return ease === null || ease.eased.mark.level === 'hold' ? null : shownEased(slots, ease.eased);
}
