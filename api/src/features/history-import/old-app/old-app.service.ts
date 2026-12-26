import { ZodError } from 'zod';
import type { RowWriter } from '../../../db/row-writer.js';
import { rowsBy } from '../../../db/rows-by.js';
import type { UserScope, UserTransaction } from '../../../db/user-scope.js';
import { childId } from '../../../engine/backup/backup-to-rows.js';
import { TimeZone } from '../../../engine/calendar/time-zone.js';
import {
  isOldAppExport,
  readOldAppExport,
  type OldAppHistory,
} from '../../../engine/import/old-app/old-app-export.js';
import { ApiError } from '../../../plugins/api-error.js';
import type { HistoryImportRepository } from '../history-import.repository.js';
import { broughtAlong, chunksOf, createPartWriter, WORKOUTS_AT_ONCE } from '../import-writer.js';
import { oldWorkoutRows, planRows, type StoredPlan } from './old-app-rows.js';
import type { OldAppFile, OldAppPreview, OldAppResult } from './old-app.schemas.js';

export interface OldAppImportDeps {
  scope: UserScope;
  writer: RowWriter;
  repository: HistoryImportRepository;
  now: () => Date;
  newId: () => string;
}

export interface OldAppImportService {
  /** What taking the file in would bring; writes nothing. */
  preview(userId: string, file: OldAppFile): Promise<OldAppPreview>;
  /**
   * Takes the program, the log, the notes and the settings of the old app in, all or nothing, and
   * makes its program the one the lifter follows. The same file again adds nothing.
   */
  import(userId: string, file: OldAppFile): Promise<OldAppResult>;
}

interface ReadExport {
  history: OldAppHistory;
  zone: TimeZone;
  stored: StoredPlan;
  /** Workouts of the file that are in the log. */
  known: Set<string>;
}

async function storedPlan(
  { repository }: OldAppImportDeps,
  trx: UserTransaction,
  history: OldAppHistory,
): Promise<StoredPlan> {
  const { program, exercises, notes, progressResets, settings } = history;
  const active = await trx
    .selectFrom('program_runs')
    .select('id')
    .where('is_active', '=', true)
    .where('deleted_at', 'is', null)
    .execute();
  const runIds = new Set([program.id, ...active.map(({ id }) => id)]);
  const runs = await repository.storedRows(trx, 'program_runs', [...runIds]);
  const noteIds = notes.map((note) => childId.note(note.exercise, note.createdAt));
  const exerciseIds = exercises.map(({ id }) => id);
  return {
    exercises: await repository.storedRows(trx, 'exercises', exerciseIds),
    program: (await repository.storedRows(trx, 'programs', [program.id])).get(program.id),
    runs: [...runs.values()],
    swaps: await rowsBy(trx, 'slot_changes', 'program_id', [program.id], true),
    notes: await repository.storedRows(trx, 'exercise_notes', noteIds),
    resets: await repository.storedRows(trx, 'progress_resets', Object.keys(progressResets)),
    settings: await repository.storedRows(trx, 'settings', Object.keys(settings)),
  };
}

const newExercisesOf = ({ history, stored }: ReadExport) =>
  history.exercises.filter(({ id }) => stored.exercises.get(id)?.deleted ?? true);

const setCountOf = ({ workouts }: OldAppHistory): number =>
  workouts.flatMap(({ exercises }) => exercises).reduce((sum, { sets }) => sum + sets.length, 0);

function previewOf(read: ReadExport): OldAppPreview {
  const { history, zone, stored, known } = read;
  const { program, workouts } = history;
  const dayOf = (moment: string | undefined) =>
    moment === undefined ? null : zone.textAt(Date.parse(moment)).slice(0, 10);
  return {
    ...{ program_id: program.id, program_name: program.name, cycle: history.cycle },
    is_known_program: stored.program?.deleted === false,
    swap_count: history.changes.length,
    new_workouts: workouts.length - known.size,
    known_workouts: known.size,
    set_count: setCountOf(history),
    note_count: history.notes.length,
    new_exercises: newExercisesOf(read).length,
    setting_count: Object.keys(history.settings).length,
    skipped: history.skipped,
    first_day: dayOf(workouts[0]?.startedAt),
    last_day: dayOf(workouts.at(-1)?.startedAt),
    warnings: history.warnings,
  };
}

const refused = (code: string, title: string) => new ApiError(400, code, title);

function createReader(deps: OldAppImportDeps) {
  return async (trx: UserTransaction, file: OldAppFile): Promise<ReadExport> => {
    if (!isOldAppExport(file.export))
      throw refused('not_an_old_app_export', 'This is not an export of the old SoreToday app');
    const zone = new TimeZone(file.time_zone);
    const history = readOldAppExport(file.export, zone);
    const ids = history.workouts.map(({ id }) => id);
    return {
      ...{ history, zone },
      stored: await storedPlan(deps, trx, history),
      known: await deps.repository.liveWorkouts(trx, ids),
    };
  };
}

function createWriter(deps: OldAppImportDeps) {
  return async (trx: UserTransaction, userId: string, { history, stored }: ReadExport) => {
    const write = createPartWriter(deps.writer, trx, userId);
    await write(planRows(deps, history, stored));
    for (const part of chunksOf(history.workouts, WORKOUTS_AT_ONCE)) {
      const ids = part.map(({ id }) => id);
      const before = await deps.repository.storedWorkouts(trx, ids);
      await write(part.flatMap((each) => oldWorkoutRows(deps, each, before.get(each.id))));
    }
    await write(await broughtAlong(deps, trx));
  };
}

export function createOldAppImportService(deps: OldAppImportDeps): OldAppImportService {
  const read = createReader(deps);
  const write = createWriter(deps);
  const attempt = async <T>(userId: string, work: (trx: UserTransaction) => Promise<T>) => {
    try {
      return await deps.scope(userId, work);
    } catch (error) {
      if (!(error instanceof ZodError)) throw error;
      throw refused('history_unreadable', 'The file holds something this app cannot keep');
    }
  };
  return {
    preview: (userId, file) => attempt(userId, async (trx) => previewOf(await read(trx, file))),
    import: (userId, file) =>
      attempt(userId, async (trx) => {
        const found = await read(trx, file);
        await write(trx, userId, found);
        const { history, known } = found;
        return {
          ...{ program_id: history.program.id, program_name: history.program.name },
          added_workouts: history.workouts.length - known.size,
          updated_workouts: known.size,
          set_count: setCountOf(history),
          created_exercises: newExercisesOf(found).length,
          note_count: history.notes.length,
        };
      }),
  };
}
