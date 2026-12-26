import {
  deletedRow,
  instantNow,
  liveRow,
  writeMoment,
  writeThrough,
  type RowWriter,
} from '../../db/row-writer.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import { pairedWith, unpairedFrom } from '../../engine/library/library-link.js';
import type { Instant } from '../../engine/sync/instant.js';
import { LIBRARY_ID_PREFIX, type ExerciseLibrary } from '../../library/exercise-library.js';
import { ApiError } from '../../plugins/api-error.js';
import { flat, type ExerciseResource } from '../../model/resources.js';
import { ROW_DATA, type RowDataOf } from '../../model/rows.js';
import { libraryData } from './exercise-detail.js';
import type { ExercisesRepository } from './exercises.repository.js';

/** The fields of an own exercise a client sets; the rest keep what the app wrote. */
export interface ExerciseFields {
  name?: string | undefined;
  primary_muscles?: string[] | undefined;
  secondary_muscles?: string[] | undefined;
  equipment?: string[] | undefined;
  input_mode?: string | null | undefined;
  note?: string | null | undefined;
  video_url?: string | null | undefined;
  is_archived?: boolean | undefined;
}

export type NewExercise = ExerciseFields & { id?: string | undefined; name: string };

export interface ExerciseWritesService {
  create(userId: string, input: NewExercise): Promise<ExerciseResource>;
  /** Changes an own exercise; one of the library or of a program takes only a video. */
  change(userId: string, id: string, change: ExerciseFields): Promise<ExerciseResource | null>;
  /** Says which library exercise it is, `chosen` or its twin; null takes the pairing back. */
  pair(userId: string, id: string, chosen: string | null): Promise<ExerciseResource | null>;
  /** Where the tips count its workouts from; null counts all of them. */
  countFrom(userId: string, id: string, from: Instant | null): Promise<boolean>;
}

export interface ExerciseWritesDeps {
  scope: UserScope;
  writer: RowWriter;
  repository: ExercisesRepository;
  library: ExerciseLibrary;
  now: () => Date;
  newId: () => string;
}

/** `fields` without the ones left out, a blank note or link taken off. */
function given(fields: ExerciseFields): Record<string, unknown> {
  const blankToNull = (text: string | null | undefined) =>
    text === undefined ? undefined : text?.trim() || null;
  const out: Record<string, unknown> = {
    ...fields,
    name: fields.name?.trim(),
    note: blankToNull(fields.note),
    video_url: blankToNull(fields.video_url),
  };
  return Object.fromEntries(Object.entries(out).filter(([, value]) => value !== undefined));
}

/** Whether the change is no more than another video, which any exercise takes. */
const isVideoOnly = (change: ExerciseFields): boolean =>
  Object.entries(change).every(([key, value]) => key === 'video_url' || value === undefined);

type Stored = { data: RowDataOf<'exercises'>; updatedAt: Instant | null };

/** The lifter's row of an exercise, or the one a library exercise begins with. */
async function storedOf(
  { repository, library }: ExerciseWritesDeps,
  trx: UserTransaction,
  id: string,
): Promise<Stored | null> {
  const row = await repository.get(trx, id);
  if (row !== null) return row;
  const entry = library.get(id);
  return entry === undefined ? null : { data: libraryData(entry), updatedAt: null };
}

/** The library exercise `chosen` stands for: itself, or the twin it is paired with. */
async function twinOf(
  { repository, library }: ExerciseWritesDeps,
  trx: UserTransaction,
  chosen: string,
): Promise<RowDataOf<'exercises'>> {
  const paired = (await repository.get(trx, chosen))?.data.library_id;
  const twin = library.get(chosen) ?? library.get(`${LIBRARY_ID_PREFIX}${paired}`);
  if (twin === undefined)
    throw new ApiError(409, 'not_library', 'Pick an exercise from the library');
  return libraryData(twin);
}

function pairing(deps: ExerciseWritesDeps) {
  return async (
    trx: UserTransaction,
    { data }: Stored,
    chosen: string | null,
  ): Promise<RowDataOf<'exercises'>> => {
    if (data.source === 'library' || data.is_archived)
      throw new ApiError(409, 'not_pairable', 'Only an own or a program exercise can be paired');
    if (chosen !== null) return pairedWith(data, await twinOf(deps, trx, chosen));
    const twin = deps.library.get(`${LIBRARY_ID_PREFIX}${data.library_id}`);
    return unpairedFrom(data, twin === undefined ? null : libraryData(twin));
  };
}

export function createExerciseWritesService(deps: ExerciseWritesDeps): ExerciseWritesService {
  const { scope, repository } = deps;
  const paired = pairing(deps);
  const store = async (
    trx: UserTransaction,
    userId: string,
    id: string,
    { data, updatedAt }: Stored,
  ) => {
    const at = updatedAt === null ? instantNow(deps.now) : writeMoment(deps.now, updatedAt);
    const row = liveRow('exercises', id, at, ROW_DATA.exercises.parse(data));
    await writeThrough(deps.writer, trx, userId, [row]);
    const written = await repository.get(trx, id);
    if (written === null) throw new Error('A written exercise was not stored');
    return flat(written);
  };
  return {
    create: (userId, input) =>
      scope(userId, async (trx) => {
        const id = input.id ?? deps.newId();
        if ((await repository.get(trx, id)) !== null)
          throw new ApiError(409, 'conflict', 'An exercise with this id is there already');
        const data = ROW_DATA.exercises.parse({ ...given(input), id: undefined, source: 'own' });
        return store(trx, userId, id, { data, updatedAt: null });
      }),
    change: (userId, id, change) =>
      scope(userId, async (trx) => {
        const old = await storedOf(deps, trx, id);
        if (old === null) return null;
        if (old.data.source !== 'own' && !isVideoOnly(change))
          throw new ApiError(
            409,
            'not_own',
            'Of an exercise that is not your own only the video can be changed',
          );
        return store(trx, userId, id, { ...old, data: { ...old.data, ...given(change) } });
      }),
    pair: (userId, id, chosen) =>
      scope(userId, async (trx) => {
        const old = await storedOf(deps, trx, id);
        if (old === null) return null;
        return store(trx, userId, id, { ...old, data: await paired(trx, old, chosen) });
      }),
    countFrom: (userId, id, from) =>
      scope(userId, async (trx) => {
        if ((await storedOf(deps, trx, id)) === null) return false;
        const { countsFrom, writtenAt } = await repository.reference(trx, id);
        if (from === null && countsFrom === null) return true;
        const at = writeMoment(deps.now, ...(writtenAt === null ? [] : [writtenAt]));
        const row =
          from === null
            ? deletedRow('progress_resets', id, at)
            : liveRow('progress_resets', id, at, { reset_at: from });
        await writeThrough(deps.writer, trx, userId, [row]);
        return true;
      }),
  };
}
