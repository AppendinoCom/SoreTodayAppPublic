import {
  deletedRow,
  liveRow,
  writeMoment,
  writeThrough,
  type RowWriter,
} from '../../db/row-writer.js';
import type { UserTransaction } from '../../db/user-scope.js';
import type { DecodedRow } from '../../model/decode.js';
import { ROW_DATA } from '../../model/rows.js';
import type { PlannedSessionsRepository } from './planned-sessions.repository.js';
import { isTemplate, withSeries } from './planned-sessions.series.js';

/** An item of the weekly plan, without when it was made and changed. */
export interface WeekItem {
  id: string;
  day: string;
  kind: 'strength' | 'cardio' | 'rest';
  sort_order: number;
  document: Record<string, unknown>;
}

/** The weekly plan as the week planner reads and writes it, inside a transaction. */
export interface PlannedWeeks {
  /** The items from `from` to `to`, series laid out, by day and place. */
  between(trx: UserTransaction, from: string, to: string): Promise<WeekItem[]>;
  /**
   * The days from `from` to `to` become `items`, as the app's `replaceFrom` does: series stay, and
   * a week of a series as its template has it needs no row. Items that did not change are left.
   */
  replace(
    trx: UserTransaction,
    userId: string,
    days: { from: string; to: string },
    items: readonly WeekItem[],
  ): Promise<void>;
  save(trx: UserTransaction, userId: string, item: WeekItem): Promise<void>;
  remove(trx: UserTransaction, userId: string, id: string): Promise<void>;
}

type Row = DecodedRow<'planned_sessions'>;

const itemOf = ({ id, data }: Row): WeekItem => ({
  id,
  day: data.day,
  kind: data.kind,
  sort_order: data.sort_order,
  document: data.document,
});

const isSame = (a: WeekItem, b: WeekItem | undefined): boolean =>
  b !== undefined &&
  a.day === b.day &&
  a.kind === b.kind &&
  a.sort_order === b.sort_order &&
  JSON.stringify(a.document) === JSON.stringify(b.document);

export function createPlannedWeeks(deps: {
  repository: PlannedSessionsRepository;
  writer: RowWriter;
  now: () => Date;
}): PlannedWeeks {
  const { repository, writer, now } = deps;
  async function between(trx: UserTransaction, from: string, to: string): Promise<WeekItem[]> {
    const stored = (await repository.between(trx, from, to)).map(itemOf);
    const templates = (await repository.templates(trx, to)).map(itemOf);
    return withSeries(stored, templates, await repository.changedIds(trx), from, to);
  }
  const rowOf = (item: WeekItem, stored: Row | undefined, at: Row['updatedAt']) => {
    const { id, ...data } = item;
    return liveRow(
      'planned_sessions',
      id,
      at,
      ROW_DATA.planned_sessions.parse({
        ...data,
        created_at: stored?.data.created_at ?? at,
        edited_at: at,
      }),
    );
  };
  return {
    between,
    async replace(trx, userId, { from, to }, items) {
      const before = new Map((await between(trx, from, to)).map((item) => [item.id, item]));
      const changed = items.filter((item) => !isSame(item, before.get(item.id)));
      const kept = new Set(items.map(({ id }) => id));
      const inDays = await repository.between(trx, from, to);
      const gone = inDays.filter((row) => !kept.has(row.id) && !isTemplate(itemOf(row)));
      const stored = new Map(
        (await Promise.all(changed.map(({ id }) => repository.get(trx, id)))).flatMap((row) =>
          row === null ? [] : [[row.id, row] as const],
        ),
      );
      const rows = [...gone, ...stored.values()];
      const at = writeMoment(now, ...rows.map(({ updatedAt }) => updatedAt));
      const writes = [
        ...gone.map(({ id }) => deletedRow('planned_sessions', id, at)),
        ...changed.map((item) => rowOf(item, stored.get(item.id), at)),
      ];
      if (writes.length > 0) await writeThrough(writer, trx, userId, writes);
    },
    async save(trx, userId, item) {
      const stored = (await repository.get(trx, item.id)) ?? undefined;
      const at = writeMoment(now, ...(stored === undefined ? [] : [stored.updatedAt]));
      await writeThrough(writer, trx, userId, [rowOf(item, stored, at)]);
    },
    async remove(trx, userId, id) {
      const stored = await repository.get(trx, id);
      if (stored === null) return;
      await writeThrough(writer, trx, userId, [
        deletedRow('planned_sessions', id, writeMoment(now, stored.updatedAt)),
      ]);
    },
  };
}
