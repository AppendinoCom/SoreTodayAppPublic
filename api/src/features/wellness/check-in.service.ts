import { liveRow, writeMoment, writeThrough, type RowWriter } from '../../db/row-writer.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import { localDay, UTC_CALENDAR } from '../../engine/calendar/lifter-calendar.js';
import {
  checkInProblems,
  type CheckInAnswers,
  type CheckInProblem,
} from '../../engine/wellness/check-in-rules.js';
import { decodeRow } from '../../model/decode.js';
import { ROW_DATA } from '../../model/rows.js';
import type { WellnessDayResource } from '../../model/wellness.js';
import { ApiError } from '../../plugins/api-error.js';
import type { WellnessService } from './wellness.service.js';

export interface CheckInService {
  /** Keeps the answers of a morning, new or changed, and answers with the day they are of. */
  save(userId: string, day: string, answers: CheckInAnswers): Promise<WellnessDayResource>;
}

export interface CheckInDeps {
  scope: UserScope;
  writer: RowWriter;
  now: () => Date;
  days: WellnessService['days'];
}

const PROBLEMS: Readonly<Record<CheckInProblem, string>> = {
  answerOutOfRange: 'An answer is one of 1 to 5',
  nightIncomplete: 'A night has a bedtime and a wake time',
  nightEmpty: 'Bedtime and wake time are the same',
  qualityWithoutNight: 'A night has a bedtime, a wake time and how well it was slept',
  restingHrOutOfRange: 'A resting heart rate is 30 to 130 bpm',
  hrvOutOfRange: 'HRV is 5 to 250 ms',
};

/** What a check-in says; anything else in a stored one is a newer app's and stays. */
const ANSWERED: ReadonlySet<string> = new Set([
  ...['soreness', 'rested', 'stress', 'bedtime', 'wakeTime', 'sleepQuality', 'restingHr', 'hrv'],
  'answeredAt',
]);

/** Every clock on Earth is at most this far ahead of UTC. */
const FURTHEST_AHEAD_MS = 14 * 3_600_000;

function checkDay(day: string, now: Date): void {
  if (day > localDay(new Date(now.getTime() + FURTHEST_AHEAD_MS), UTC_CALENDAR))
    throw new ApiError(400, 'day_to_come', 'A morning still to come has no check-in');
}

async function storedCheckIn(trx: UserTransaction, day: string) {
  const record = await trx
    .selectFrom('wellness_check_ins')
    .selectAll()
    .where('id', '=', day)
    .executeTakeFirst();
  return record === undefined ? null : decodeRow('wellness_check_ins', record);
}

const rounded = (value: number): number => Math.round(value * 10) / 10;

export function createCheckInService({ scope, writer, now, days }: CheckInDeps): CheckInService {
  return {
    async save(userId, day, answers) {
      checkDay(day, now());
      const [problem] = checkInProblems(answers);
      if (problem !== undefined) throw new ApiError(400, 'invalid_check_in', PROBLEMS[problem]);
      await scope(userId, async (trx) => {
        const stored = await storedCheckIn(trx, day);
        const kept = stored === null || stored.deleted ? {} : stored.data.document;
        const at = writeMoment(now, ...(stored === null ? [] : [stored.updatedAt]));
        const { hrv, ...said } = answers;
        const document = {
          ...Object.fromEntries(Object.entries(kept).filter(([key]) => !ANSWERED.has(key))),
          ...said,
          ...(hrv !== undefined && { hrv: rounded(hrv) }),
          answeredAt: at,
        };
        const data = ROW_DATA.wellness_check_ins.parse({ day, document });
        await writeThrough(writer, trx, userId, [liveRow('wellness_check_ins', day, at, data)]);
      });
      const [saved] = await days(userId, { from: day, to: day });
      if (saved === undefined) throw new ApiError(409, 'conflict', 'The check-in was not taken');
      return saved;
    },
  };
}
