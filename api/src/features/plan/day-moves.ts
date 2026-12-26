import {
  deletedRow,
  liveRow,
  writeMoment,
  writeThrough,
  type RowWriter,
} from '../../db/row-writer.js';
import type { UserTransaction } from '../../db/user-scope.js';
import { weekStart } from '../../engine/plan/week-plan.js';
import { ROW_DATA } from '../../model/rows.js';
import type { PlanRepository } from './plan.repository.js';

/**
 * Training one day of a week on another (`day_moves`): of the week of routines and of a program on
 * its schedule alike. The plan of every week stays; a move is over when its week is.
 */
export interface DayMoves {
  /** Trains the workout of `from` on `to`; two days with one each trade. */
  add(
    trx: UserTransaction,
    userId: string,
    move: { from: string; to: string; today: string },
  ): Promise<void>;
  /** Takes the last move of a day back and answers where it had gone; null without one. */
  takeBack(trx: UserTransaction, userId: string, from: string): Promise<string | null>;
}

export interface DayMovesDeps {
  repository: Pick<PlanRepository, 'dayMoves'>;
  writer: RowWriter;
  now: () => Date;
  newId: () => string;
}

export function createDayMoves({ repository, writer, now, newId }: DayMovesDeps): DayMoves {
  return {
    async add(trx, userId, { from, to, today }) {
      const stored = await repository.dayMoves(trx);
      // The moves of the weeks that are over are forgotten, as the app does with each new one.
      const over = stored.filter(({ data }) => data.from_day < weekStart(today));
      const at = writeMoment(now, ...stored.map(({ updatedAt }) => updatedAt));
      const data = ROW_DATA.day_moves.parse({ from_day: from, to_day: to, moved_at: at });
      await writeThrough(writer, trx, userId, [
        ...over.map(({ id }) => deletedRow('day_moves', id, at)),
        liveRow('day_moves', `move-${newId()}`, at, data),
      ]);
    },
    async takeBack(trx, userId, from) {
      const [last] = (await repository.dayMoves(trx))
        .filter(({ data }) => data.from_day === from)
        .sort((a, b) => b.data.moved_at.localeCompare(a.data.moved_at));
      if (last === undefined) return null;
      const at = writeMoment(now, last.updatedAt);
      await writeThrough(writer, trx, userId, [deletedRow('day_moves', last.id, at)]);
      return last.data.to_day;
    },
  };
}
