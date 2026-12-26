import {
  deletedRow,
  liveRow,
  writeMoment,
  writeThrough,
  type RowWriter,
} from '../../db/row-writer.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import { withCardio } from '../../engine/cardio/planned-item.js';
import { flat } from '../../model/resources.js';
import { ROW_DATA, type RowDataOf } from '../../model/rows.js';
import type { PlannedSessionsRepository } from './planned-sessions.repository.js';
import { withSeries } from './planned-sessions.series.js';

/** An item of the weekly plan as the API shows it. */
export type PlannedSessionView = ReturnType<typeof flat<'planned_sessions'>>;

export interface PlannedSessionInput {
  day: string;
  kind: RowDataOf<'planned_sessions'>['kind'];
  sort_order?: number | undefined;
  document?: Record<string, unknown> | undefined;
}

export interface PlannedSessionsService {
  /**
   * The items from `from` to `to`, both counted, by day and their place in the day; a weekly
   * series with each of its weeks there (`planned-sessions.series.ts`).
   */
  between(userId: string, from: string, to: string): Promise<PlannedSessionView[]>;
  get(userId: string, id: string): Promise<PlannedSessionView | null>;
  /** Creates the item or replaces it whole; it keeps the moment it was first made. */
  put(
    userId: string,
    id: string,
    input: PlannedSessionInput,
  ): Promise<{ session: PlannedSessionView; created: boolean }>;
  remove(userId: string, id: string): Promise<boolean>;
}

/** The items without the workouts they name that were deleted since: those are to be done again. */
async function withLiveWorkouts(
  repository: PlannedSessionsRepository,
  trx: UserTransaction,
  sessions: PlannedSessionView[],
): Promise<PlannedSessionView[]> {
  const named = sessions.flatMap(({ document: { workoutId } }) => workoutId ?? []);
  const kept = await repository.workoutsOf(trx, named);
  return sessions.map((session) => {
    const { workoutId, ...document } = session.document;
    return workoutId === undefined || kept.has(workoutId) ? session : { ...session, document };
  });
}

export interface PlannedSessionsDeps {
  scope: UserScope;
  writer: RowWriter;
  repository: PlannedSessionsRepository;
  now: () => Date;
}

export function createPlannedSessionsService(deps: PlannedSessionsDeps): PlannedSessionsService {
  const { scope, repository } = deps;
  return {
    between: (userId, from, to) =>
      scope(userId, async (trx) =>
        withLiveWorkouts(
          repository,
          trx,
          withSeries(
            (await repository.between(trx, from, to)).map(flat),
            (await repository.templates(trx, to)).map(flat),
            await repository.changedIds(trx),
            from,
            to,
          ),
        ),
      ),
    get: (userId, id) =>
      scope(userId, async (trx) => {
        const row = await repository.get(trx, id);
        if (row === null) return null;
        return (await withLiveWorkouts(repository, trx, [flat(row)]))[0] ?? null;
      }),
    put: (userId, id, input) =>
      scope(userId, async (trx) => {
        const existing = await repository.get(trx, id);
        const at = writeMoment(deps.now, ...(existing ? [existing.updatedAt] : []));
        const data = ROW_DATA.planned_sessions.parse({
          day: input.day,
          kind: input.kind,
          sort_order: input.sort_order ?? 0,
          document: withCardio(input.document ?? {}),
          created_at: existing?.data.created_at ?? at,
          edited_at: at,
        });
        await writeThrough(deps.writer, trx, userId, [liveRow('planned_sessions', id, at, data)]);
        const stored = await repository.get(trx, id);
        if (stored === null) throw new Error('A planned session was not stored');
        return { session: flat(stored), created: existing === null };
      }),
    remove: (userId, id) =>
      scope(userId, async (trx) => {
        const row = await repository.get(trx, id);
        if (row === null) return false;
        await writeThrough(deps.writer, trx, userId, [
          deletedRow('planned_sessions', id, writeMoment(deps.now, row.updatedAt)),
        ]);
        return true;
      }),
  };
}
