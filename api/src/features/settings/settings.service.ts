import {
  deletedRow,
  liveRow,
  writeMoment,
  writeThrough,
  type RowWriter,
} from '../../db/row-writer.js';
import type { UserScope } from '../../db/user-scope.js';
import type { Instant } from '../../engine/sync/instant.js';
import { ROW_DATA } from '../../model/rows.js';
import type { SettingsRepository } from './settings.repository.js';

export type JsonValue =
  null | boolean | number | string | JsonValue[] | { [key: string]: JsonValue };

export interface SettingView {
  key: string;
  value: JsonValue;
  updated_at: Instant;
}

export interface SettingsService {
  list(userId: string): Promise<SettingView[]>;
  /** Writes the changed settings in one sync batch; a null value forgets the key. */
  change(userId: string, changes: Record<string, unknown>): Promise<SettingView[]>;
}

export interface SettingsDeps {
  scope: UserScope;
  writer: RowWriter;
  repository: SettingsRepository;
  now: () => Date;
}

const viewOf = (row: {
  id: string;
  data: { value?: unknown };
  updatedAt: Instant;
}): SettingView => ({
  key: row.id,
  value: row.data.value as JsonValue,
  updated_at: row.updatedAt,
});

export function createSettingsService(deps: SettingsDeps): SettingsService {
  const { scope, repository } = deps;
  return {
    list: (userId) => scope(userId, async (trx) => (await repository.list(trx)).map(viewOf)),
    change: (userId, changes) =>
      scope(userId, async (trx) => {
        const keys = Object.keys(changes);
        if (keys.length === 0) return (await repository.list(trx)).map(viewOf);
        const existing = await repository.byIds(trx, keys);
        const at = writeMoment(deps.now, ...existing.map((row) => row.updatedAt));
        const rows = keys.map((key) => {
          const value = changes[key];
          if (value === null) return deletedRow('settings', key, at);
          return liveRow('settings', key, at, ROW_DATA.settings.parse({ value }));
        });
        await writeThrough(deps.writer, trx, userId, rows);
        return (await repository.list(trx)).map(viewOf);
      }),
  };
}
