import { liveRow, writeMoment, writeThrough, type RowWriter } from '../../db/row-writer.js';
import type { UserTransaction } from '../../db/user-scope.js';
import { ROW_DATA, type RowDataOf } from '../../model/rows.js';
import type { PlannedSessionsRepository } from './planned-sessions.repository.js';
import { isTemplate, occurrenceOf, seriesDays } from './planned-sessions.series.js';

/** An item of the weekly plan, or one week of a series that is not stored on its own yet. */
export interface PlannedItem {
  id: string;
  data: RowDataOf<'planned_sessions'>;
  /** When its own row last changed; null for a week the series still stands for. */
  updatedAt: Parameters<typeof writeMoment>[1] | null;
}

/** What starting a workout from the weekly plan needs of the plan. */
export interface PlannedStarts {
  item(trx: UserTransaction, id: string): Promise<PlannedItem | null>;
  /**
   * Says on a cardio item which workout was started from it, as the app does; a week of a series
   * gets a row of its own by it. Lifting is known by its day instead.
   */
  link(trx: UserTransaction, userId: string, id: string, workoutId: string): Promise<void>;
}

export function createPlannedStarts(deps: {
  repository: PlannedSessionsRepository;
  writer: RowWriter;
  now: () => Date;
}): PlannedStarts {
  const { repository } = deps;
  async function weekOfSeries(trx: UserTransaction, id: string): Promise<PlannedItem | null> {
    const at = id.lastIndexOf('@');
    const day = id.slice(at + 1);
    if (at < 1 || !/^\d{4}-\d{2}-\d{2}$/.test(day)) return null;
    const row = await repository.get(trx, id.slice(0, at));
    if (row === null) return null;
    const template = { id: row.id, ...row.data };
    if (!isTemplate(template) || !seriesDays(template, day, day).includes(day)) return null;
    const { id: ownId, ...data } = occurrenceOf(template, day);
    return { id: ownId, data, updatedAt: null };
  }
  const starts: PlannedStarts = {
    async item(trx, id) {
      const row = await repository.get(trx, id);
      if (row === null) return weekOfSeries(trx, id);
      // A series itself is on no day; its weeks are.
      return isTemplate({ id, ...row.data })
        ? null
        : { id, data: row.data, updatedAt: row.updatedAt };
    },
    async link(trx, userId, id, workoutId) {
      const item = await starts.item(trx, id);
      if (item?.data.kind !== 'cardio') return;
      const { data, updatedAt } = item;
      const at = writeMoment(deps.now, ...(updatedAt === null ? [] : [updatedAt]));
      await writeThrough(deps.writer, trx, userId, [
        liveRow(
          'planned_sessions',
          id,
          at,
          ROW_DATA.planned_sessions.parse({
            ...data,
            document: { ...data.document, workoutId },
            edited_at: at,
          }),
        ),
      ]);
    },
  };
  return starts;
}
