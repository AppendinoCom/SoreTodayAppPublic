import {
  deletedRow,
  liveRow,
  writeMoment,
  writeThrough,
  type RowWriter,
} from '../../db/row-writer.js';
import type { UserScope } from '../../db/user-scope.js';
import { flat } from '../../model/resources.js';
import { ROW_DATA } from '../../model/rows.js';
import type { BodyWeightRange, BodyWeightsRepository } from './body-weights.repository.js';

export type BodyWeightView = ReturnType<typeof flat<'body_weights'>>;

export interface BodyWeightsService {
  /** Logs the weight of a day; a day has one weigh-in, so a second one replaces the first. */
  log(
    userId: string,
    input: { day: string; kilograms: number },
  ): Promise<{ weighIn: BodyWeightView; created: boolean }>;
  list(userId: string, range: BodyWeightRange): Promise<BodyWeightView[]>;
  remove(userId: string, id: string): Promise<boolean>;
}

export interface BodyWeightsDeps {
  scope: UserScope;
  writer: RowWriter;
  repository: BodyWeightsRepository;
  now: () => Date;
  newId: () => string;
}

export function createBodyWeightsService(deps: BodyWeightsDeps): BodyWeightsService {
  const { scope, repository } = deps;
  return {
    log: (userId, input) =>
      scope(userId, async (trx) => {
        const existing = await repository.onDay(trx, input.day);
        const at = writeMoment(deps.now, ...(existing ? [existing.updatedAt] : []));
        const id = existing?.id ?? deps.newId();
        const data = ROW_DATA.body_weights.parse(input);
        await writeThrough(deps.writer, trx, userId, [liveRow('body_weights', id, at, data)]);
        const stored = await repository.get(trx, id);
        if (stored === null) throw new Error('A weigh-in was not stored');
        return { weighIn: flat(stored), created: existing === null };
      }),
    list: (userId, range) =>
      scope(userId, async (trx) => (await repository.list(trx, range)).map(flat)),
    remove: (userId, id) =>
      scope(userId, async (trx) => {
        const row = await repository.get(trx, id);
        if (row === null) return false;
        await writeThrough(deps.writer, trx, userId, [
          deletedRow('body_weights', id, writeMoment(deps.now, row.updatedAt)),
        ]);
        return true;
      }),
  };
}
