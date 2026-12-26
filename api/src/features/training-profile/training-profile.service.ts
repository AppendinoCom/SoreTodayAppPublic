import { liveRow, writeMoment, writeThrough, type RowWriter } from '../../db/row-writer.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import type { DecodedRow } from '../../model/decode.js';
import { ROW_DATA } from '../../model/rows.js';
import type { TrainingProfileRepository } from './training-profile.repository.js';
import {
  FIELD_SCHEMA,
  PROFILE_FIELDS,
  STORED_KEY,
  TRAINING_PROFILE_KEY,
  type TrainingProfileChange,
  type TrainingProfileView,
} from './training-profile.schemas.js';

export interface TrainingProfileService {
  get(userId: string): Promise<TrainingProfileView>;
  /** Changes the fields sent and keeps every other stored key (newer apps may add some). */
  update(userId: string, change: TrainingProfileChange): Promise<TrainingProfileView>;
}

export interface TrainingProfileDeps {
  scope: UserScope;
  writer: RowWriter;
  repository: TrainingProfileRepository;
  now: () => Date;
}

type Stored = Record<string, unknown>;

/** The live stored map; a missing, deleted or non-object setting reads as empty. */
export function storedProfile(row: DecodedRow<'settings'> | null): Stored {
  const value: unknown = row === null || row.deleted ? null : row.data.value;
  return typeof value === 'object' && value !== null && !Array.isArray(value)
    ? (value as Stored)
    : {};
}

/** The stored map as the API shows it: unknown or invalid values read as not set, as in the app. */
export function profileView(stored: Stored, updatedAt: string | null): TrainingProfileView {
  const view: Record<string, unknown> = { updated_at: updatedAt };
  for (const field of PROFILE_FIELDS) {
    const parsed = FIELD_SCHEMA[field].safeParse(stored[STORED_KEY[field]]);
    view[field] = parsed.success ? parsed.data : null;
  }
  return view as TrainingProfileView;
}

/** The stored map with a change applied; null removes the key. */
export function applyChange(stored: Stored, change: TrainingProfileChange): Stored {
  const next: Stored = { ...stored };
  for (const field of PROFILE_FIELDS) {
    const value = change[field];
    if (value === undefined) continue;
    if (value === null) delete next[STORED_KEY[field]];
    else next[STORED_KEY[field]] = value;
  }
  return next;
}

export function createTrainingProfileService(deps: TrainingProfileDeps): TrainingProfileService {
  const { scope, repository } = deps;
  const read = async (trx: UserTransaction) => {
    const row = await repository.get(trx, TRAINING_PROFILE_KEY);
    const live = row !== null && !row.deleted;
    return { row, view: profileView(storedProfile(row), live ? row.updatedAt : null) };
  };
  return {
    get: (userId) => scope(userId, async (trx) => (await read(trx)).view),
    update: (userId, change) =>
      scope(userId, async (trx) => {
        const { row, view } = await read(trx);
        if (!Object.values(change).some((value) => value !== undefined)) return view;
        const at = writeMoment(deps.now, ...(row ? [row.updatedAt] : []));
        const data = ROW_DATA.settings.parse({ value: applyChange(storedProfile(row), change) });
        await writeThrough(deps.writer, trx, userId, [
          liveRow('settings', TRAINING_PROFILE_KEY, at, data),
        ]);
        return (await read(trx)).view;
      }),
  };
}
