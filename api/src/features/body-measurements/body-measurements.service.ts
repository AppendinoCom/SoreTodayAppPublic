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
import type {
  BodyMeasurementQuery,
  BodyMeasurementsRepository,
} from './body-measurements.repository.js';

export type BodyMeasurementView = ReturnType<typeof flat<'body_measurements'>>;

export interface BodyMeasurementInput {
  day: string;
  kind: string;
  value: number;
}

export interface BodyMeasurementsService {
  /** Logs a measurement; a day has one of each kind, so a second one replaces the first. */
  log(
    userId: string,
    input: BodyMeasurementInput,
  ): Promise<{ measurement: BodyMeasurementView; created: boolean }>;
  list(userId: string, query: BodyMeasurementQuery): Promise<BodyMeasurementView[]>;
  remove(userId: string, id: string): Promise<boolean>;
}

export interface BodyMeasurementsDeps {
  scope: UserScope;
  writer: RowWriter;
  repository: BodyMeasurementsRepository;
  now: () => Date;
  newId: () => string;
}

export function createBodyMeasurementsService(deps: BodyMeasurementsDeps): BodyMeasurementsService {
  const { scope, repository } = deps;
  return {
    log: (userId, input) =>
      scope(userId, async (trx) => {
        const existing = await repository.onDay(trx, input.day, input.kind);
        const at = writeMoment(deps.now, ...(existing ? [existing.updatedAt] : []));
        const id = existing?.id ?? deps.newId();
        const data = ROW_DATA.body_measurements.parse(input);
        await writeThrough(deps.writer, trx, userId, [liveRow('body_measurements', id, at, data)]);
        const stored = await repository.get(trx, id);
        if (stored === null) throw new Error('A body measurement was not stored');
        return { measurement: flat(stored), created: existing === null };
      }),
    list: (userId, query) =>
      scope(userId, async (trx) => (await repository.list(trx, query)).map(flat)),
    remove: (userId, id) =>
      scope(userId, async (trx) => {
        const row = await repository.get(trx, id);
        if (row === null) return false;
        await writeThrough(deps.writer, trx, userId, [
          deletedRow('body_measurements', id, writeMoment(deps.now, row.updatedAt)),
        ]);
        return true;
      }),
  };
}
