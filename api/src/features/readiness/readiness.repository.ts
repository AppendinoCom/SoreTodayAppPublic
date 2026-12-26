import type { UserTransaction } from '../../db/user-scope.js';
import type { Instant } from '../../engine/sync/instant.js';
import {
  dayOfReadinessPlanKey,
  READINESS_PLAN_PREFIX,
} from '../../engine/wellness/readiness-plan.js';
import { decodeRow } from '../../model/decode.js';

/** A day's answer as it is stored; a null value is one that was taken back. */
export interface StoredAnswer {
  day: string;
  value: unknown;
  updatedAt: Instant;
}

/** What the day's Readiness and its answer are read from. Health data: nothing here is logged. */
export interface ReadinessRepository {
  /** Every answer there is, those taken back too. */
  answers(trx: UserTransaction): Promise<StoredAnswer[]>;
  /** The numbers the phone sent for the day; null without them. */
  snapshot(trx: UserTransaction, day: string): Promise<Record<string, unknown> | null>;
  /** The lifter's own workouts since a moment, and which of them Readiness changed. */
  workoutsSince(trx: UserTransaction, moment: string): Promise<{ id: string; isEased: boolean }[]>;
}

export function createReadinessRepository(): ReadinessRepository {
  return {
    async answers(trx) {
      const rows = await trx
        .selectFrom('settings')
        .selectAll()
        .where('id', 'like', `${READINESS_PLAN_PREFIX}%`)
        .execute();
      return rows.flatMap((record) => {
        const day = dayOfReadinessPlanKey(record.id);
        if (day === null) return [];
        const { data, updatedAt } = decodeRow('settings', record);
        return [{ day, value: record.deleted_at === null ? data.value : null, updatedAt }];
      });
    },
    async snapshot(trx, day) {
      const record = await trx
        .selectFrom('wellness_days')
        .selectAll()
        .where('deleted_at', 'is', null)
        .where('id', '=', day)
        .executeTakeFirst();
      if (record === undefined) return null;
      return decodeRow('wellness_days', record).data.document.scores ?? null;
    },
    async workoutsSince(trx, moment) {
      const rows = await trx
        .selectFrom('workouts')
        .select(['id', 'readiness'])
        .where('deleted_at', 'is', null)
        .where('imported_from', 'is', null)
        .where('started_at', '>=', moment)
        .execute();
      return rows.map(({ id, readiness }) => ({ id, isEased: readiness !== null }));
    },
  };
}
