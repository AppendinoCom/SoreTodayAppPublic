import { ZodError } from 'zod';
import type { RowWriter } from '../../db/row-writer.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import { TimeZone } from '../../engine/calendar/time-zone.js';
import {
  convertHistory,
  importedWorkoutId,
  type HistoryImport,
} from '../../engine/import/convert-history.js';
import { CsvTooLongError } from '../../engine/import/csv-table.js';
import {
  ForeignFileError,
  withoutWalks,
  type ForeignHistory,
} from '../../engine/import/foreign-history.js';
import { ForeignNameMatcher } from '../../engine/import/foreign-names.js';
import { readForeignHistory } from '../../engine/import/read-history.js';
import type { KnownExercise } from '../../engine/import/resolve-names.js';
import type { WeightUnit } from '../../engine/loads/lifter-unit.js';
import type { DecodedRow } from '../../model/decode.js';
import { ApiError } from '../../plugins/api-error.js';
import type { HistoryImportRepository } from './history-import.repository.js';
import {
  formatNameOf,
  HISTORY_FORMATS,
  MAX_FILE_ROWS,
  type HistoryFile,
  type HistoryPreview,
  type HistoryResult,
} from './history-import.schemas.js';
import { exerciseRow, importedNoteId, noteRow, workoutRows } from './history-rows.js';
import {
  broughtAlong,
  chunksOf,
  createPartWriter,
  NOTES_AT_ONCE,
  WORKOUTS_AT_ONCE,
} from './import-writer.js';

export interface HistoryImportDeps {
  scope: UserScope;
  writer: RowWriter;
  repository: HistoryImportRepository;
  /** The bundled library, whose entries carry the ids workouts name them by. */
  library: readonly { id: string; name: string }[];
  /** The lifter's exercises. */
  exercises(trx: UserTransaction): Promise<DecodedRow<'exercises'>[]>;
  /** The names of these exercises, of the lifter's or the library's; unknown ones are left out. */
  names(trx: UserTransaction, ids: readonly string[]): Promise<Map<string, string>>;
  weightUnit(trx: UserTransaction): Promise<WeightUnit>;
  now: () => Date;
  newId: () => string;
}

export interface HistoryImportService {
  /** What taking the file in would bring; writes nothing. */
  preview(userId: string, file: HistoryFile): Promise<HistoryPreview>;
  /** Writes it all or nothing. The same file again writes over what it brought and adds nothing. */
  import(userId: string, file: HistoryFile): Promise<HistoryResult>;
}

/** Why the file was not taken, in words of the contract. */
function refusal(error: unknown): unknown {
  if (error instanceof CsvTooLongError)
    return new ApiError(400, 'history_too_long', error.message, { max_rows: error.maxRows });
  if (error instanceof ZodError)
    return new ApiError(400, 'history_unreadable', 'The file holds something this app cannot keep');
  if (!(error instanceof ForeignFileError)) return error;
  const { column, looksLike } = error.about;
  const code = {
    empty: 'history_empty',
    missingColumn: 'history_missing_column',
    noSets: 'history_no_sets',
  }[error.problem];
  return new ApiError(400, code, 'The file is not an export this app can read', {
    ...(column && { column }),
    ...(looksLike && { looks_like: formatNameOf(looksLike) }),
  });
}

/** A file read against the lifter's log. */
interface ReadFile {
  import: HistoryImport;
  zone: TimeZone;
  /** Workouts an earlier import brought. */
  known: Set<string>;
  /** Workouts of this app's own export that are still in the log and are left out. */
  ownWorkouts: number;
}

const knownExercise = ({ id, data }: DecodedRow<'exercises'>): KnownExercise => ({
  ...{ id, name: data.name, source: data.source, isArchived: data.is_archived },
});

function createReader(deps: HistoryImportDeps) {
  const matcher = new ForeignNameMatcher(deps.library);

  /** The history without the workouts it was exported from, which are still in this log. */
  async function withoutOwn(trx: UserTransaction, history: ForeignHistory) {
    const sources = history.workouts.flatMap(({ sourceId }) => sourceId ?? []);
    const own = await deps.repository.liveWorkouts(trx, sources);
    const workouts = history.workouts.filter(({ sourceId }) => !sourceId || !own.has(sourceId));
    return { history: { ...history, workouts }, ownWorkouts: own.size };
  }

  return async (trx: UserTransaction, file: HistoryFile): Promise<ReadFile> => {
    const picked = new Map(Object.entries(file.picked));
    const known = await deps.names(trx, [...picked.values()]);
    const unknown = [...picked.values()].find((id) => !known.has(id));
    if (unknown !== undefined)
      throw new ApiError(400, 'unknown_exercise', `There is no exercise ${unknown}`);
    const zone = new TimeZone(file.time_zone);
    // A zero byte is no text to the database; a spreadsheet saved as UTF-16 is full of them.
    const text = file.text.replaceAll('\u0000', '');
    const read = readForeignHistory(HISTORY_FORMATS[file.format], text, {
      zone,
      assumedUnit: file.weight_unit ?? (await deps.weightUnit(trx)),
      maxRows: MAX_FILE_ROWS,
    });
    const taken = file.include_walks ? read : withoutWalks(read);
    const { history, ownWorkouts } = await withoutOwn(trx, taken);
    const existing = (await deps.exercises(trx)).map(knownExercise);
    const converted = convertHistory(history, { matcher, existing, picked });
    const ids = history.workouts.map(({ key }) => importedWorkoutId(key));
    return {
      ...{ import: converted, zone, ownWorkouts },
      known: await deps.repository.liveWorkouts(trx, ids),
    };
  };
}

const setCountOf = ({ workouts }: HistoryImport): number =>
  workouts.reduce(
    (count, { exercises }) => exercises.reduce((sum, { sets }) => sum + sets.length, count),
    0,
  );

function previewOf(read: ReadFile, exerciseNames: ReadonlyMap<string, string>): HistoryPreview {
  const { history, names, workouts, notes } = read.import;
  const created = new Map(names.newExercises.map(({ id, name }) => [id, name]));
  const dayOf = (moment: number | undefined) =>
    moment === undefined ? null : read.zone.textAt(moment).slice(0, 10);
  return {
    format: formatNameOf(history.format),
    weight_unit: history.weightUnit,
    is_unit_stated: history.isUnitStated,
    new_workouts: workouts.length - read.known.size,
    known_workouts: read.known.size,
    own_workouts: read.ownWorkouts,
    set_count: setCountOf(read.import),
    note_count: notes.length,
    skipped_rows: history.skippedRows,
    walk_workouts: history.walks?.length ?? 0,
    first_day: dayOf(workouts[0]?.startedAt),
    last_day: dayOf(workouts.at(-1)?.startedAt),
    names: [...names.byName.values()]
      .map(({ name, exerciseId, origin, setCount }) => ({
        ...{ name, set_count: setCount, exercise_id: exerciseId, origin },
        exercise_name: created.get(exerciseId) ?? exerciseNames.get(exerciseId) ?? name,
      }))
      .sort((a, b) => a.name.toLowerCase().localeCompare(b.name.toLowerCase())),
  };
}

function createImportWriter(deps: HistoryImportDeps) {
  const { repository } = deps;
  return async (trx: UserTransaction, userId: string, { import: brought }: ReadFile) => {
    const { names, notes, workouts } = brought;
    const write = createPartWriter(deps.writer, trx, userId);
    const exerciseIds = names.newExercises.map(({ id }) => id);
    const exercises = await repository.storedRows(trx, 'exercises', exerciseIds);
    await write(names.newExercises.flatMap((e) => exerciseRow(deps, e, exercises.get(e.id))));
    for (const part of chunksOf(workouts, WORKOUTS_AT_ONCE)) {
      const ids = part.map(({ id }) => id);
      const stored = await repository.storedWorkouts(trx, ids);
      await write(part.flatMap((workout) => workoutRows(deps, workout, stored.get(workout.id))));
    }
    // Two workouts of one exercise that began at the same moment have one note, the later one's.
    const unique = [...new Map(notes.map((note) => [importedNoteId(note), note])).entries()];
    for (const part of chunksOf(unique, NOTES_AT_ONCE)) {
      const ids = part.map(([id]) => id);
      const stored = await repository.storedRows(trx, 'exercise_notes', ids);
      await write(part.flatMap(([id, note]) => noteRow(deps, note, stored.get(id))));
    }
    await write(await broughtAlong(deps, trx));
  };
}

export function createHistoryImportService(deps: HistoryImportDeps): HistoryImportService {
  const read = createReader(deps);
  const write = createImportWriter(deps);
  const attempt = async <T>(userId: string, work: (trx: UserTransaction) => Promise<T>) => {
    try {
      return await deps.scope(userId, work);
    } catch (error) {
      throw refusal(error);
    }
  };
  return {
    preview: (userId, file) =>
      attempt(userId, async (trx) => {
        const found = await read(trx, file);
        const ids = [...found.import.names.byName.values()].map(({ exerciseId }) => exerciseId);
        return previewOf(found, await deps.names(trx, [...new Set(ids)]));
      }),
    import: (userId, file) =>
      attempt(userId, async (trx) => {
        const found = await read(trx, file);
        if (found.import.workouts.length > 0) await write(trx, userId, found);
        return {
          added_workouts: found.import.workouts.length - found.known.size,
          updated_workouts: found.known.size,
          set_count: setCountOf(found.import),
          created_exercises: found.import.names.newExercises.length,
          note_count: found.import.notes.length,
        };
      }),
  };
}
