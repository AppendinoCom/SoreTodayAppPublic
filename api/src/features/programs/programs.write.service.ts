import {
  sameWeeks,
  slotIdsOf,
  trainedConflict,
  weekNow,
  weeksAsTheyAre,
  type WeeksFrom,
} from '../../engine/plan/week-edits.js';
import { programWithFreshPercentOf } from '../../engine/plan/percent-slots.js';
import type { JsonRecord } from '../../engine/plan/program-day.js';
import type { Instant } from '../../engine/sync/instant.js';
import type { IncomingRow } from '../../engine/sync/rows.js';
import { ApiError } from '../../plugins/api-error.js';
import {
  deletedRow,
  liveRow,
  writeMoment,
  writeThrough,
  type RowWriter,
} from '../../db/row-writer.js';
import type { PlanLoadsReader } from '../../db/plan-loads.js';
import type { UserScope } from '../../db/user-scope.js';
import type { ProgramDocumentInput } from '../../model/documents.js';
import type { ProgramResource } from '../../model/resources.js';
import { ROW_DATA } from '../../model/rows.js';
import { programResourceOf } from './programs.service.js';
import type { ProgramParts, ProgramsRepository } from './programs.repository.js';

export type ProgramDocument = ProgramDocumentInput;

export interface ProgramInput {
  document: ProgramDocument;
}

export interface ProgramChange {
  document?: ProgramDocument | undefined;
  name?: string | undefined;
  /** Where each week of the document was before; without it they are where they were. */
  weeks_from?: (number | null)[] | undefined;
}

export interface ProgramWritesService {
  create(userId: string, input: ProgramInput): Promise<ProgramResource>;
  change(userId: string, id: string, change: ProgramChange): Promise<ProgramResource | null>;
  remove(userId: string, id: string): Promise<boolean>;
}

export interface ProgramWritesDeps {
  scope: UserScope;
  writer: RowWriter;
  repository: ProgramsRepository;
  planLoads: PlanLoadsReader;
  now: () => Date;
}

function documentWith(
  document: ProgramDocument | Record<string, unknown>,
  id: string,
  name?: string,
): Record<string, unknown> {
  return { ...document, id, name: name ?? document['name'] };
}

const TRAINED = {
  day: 'A day with workouts logged stays in the program; take its exercises out to make it a rest day',
  week: 'Weeks already trained in this cycle keep their place, so the log stays with its week',
};

function weeksFromOf(edited: JsonRecord, given: WeeksFrom | undefined): WeeksFrom {
  const now = weeksAsTheyAre(edited);
  if (given === undefined) return now;
  if (given.length !== now.length && !(given.length === 0 && now.length === 1))
    throw new ApiError(400, 'validation_failed', 'weeks_from names every week of the document');
  return given.length === 0 ? now : given;
}

/**
 * What a new document does to the rest of the program (the app's `saveEdited`): the lifter's
 * changes move with their week or go with their slot, and "up next" follows the log again when the
 * weeks are not the ones they were.
 */
function rowsAfterEdit(parts: ProgramParts, edited: JsonRecord, from: WeeksFrom, at: Instant) {
  const saved = parts.program.data.document as JsonRecord;
  const cycle = parts.run?.data.cycle ?? 1;
  const slots = slotIdsOf(edited);
  const rows: IncomingRow[] = parts.changes.flatMap(({ id, data }) => {
    if (!slots.has(data.slot_id)) return [deletedRow('slot_changes', id, at)];
    const week_number = data.cycle === cycle ? weekNow(data.week_number, from) : data.week_number;
    return week_number === data.week_number
      ? []
      : [liveRow('slot_changes', id, at, { ...data, week_number })];
  });
  if (parts.run !== null && parts.run.data.next_day_id !== null && !sameWeeks(saved, from)) {
    const pointer = { next_week_number: null, next_day_id: null, next_set_at: null };
    rows.push(liveRow('program_runs', parts.run.id, at, { ...parts.run.data, ...pointer }));
  }
  return rows;
}

function editedRows(parts: ProgramParts, change: ProgramChange, at: Instant): IncomingRow[] {
  if (change.document === undefined) return [];
  const edited = change.document as JsonRecord;
  const from = weeksFromOf(edited, change.weeks_from);
  const saved = parts.program.data.document as JsonRecord;
  const conflict = trainedConflict(saved, edited, from, parts.trained);
  if (conflict !== null) throw new ApiError(409, `trained_${conflict}`, TRAINED[conflict]);
  return rowsAfterEdit(parts, edited, from, at);
}

/** The app's rule: a program goes only once the lifter no longer follows it. */
function refuseFollowed({ run }: ProgramParts): void {
  if (run?.data.is_active !== true) return;
  throw new ApiError(
    409,
    'program_is_active',
    'This program is being followed; stop it or start another one, then delete it',
  );
}

/** The moment to write a program at together with its run and the lifter's changes. */
const momentAfter = (
  { now }: ProgramWritesDeps,
  { program, run, changes }: ProgramParts,
): Instant =>
  writeMoment(
    now,
    program.updatedAt,
    ...(run === null ? [] : [run.updatedAt]),
    ...changes.map((swap) => swap.updatedAt),
  );

/**
 * A program goes with its run and the lifter's changes, as in the app: a plan added again under
 * the same id starts clean. The workouts keep their own copy of what was planned.
 */
const deletedRows = ({ program, run, changes }: ProgramParts, at: Instant): IncomingRow[] => [
  ...changes.map(({ id }) => deletedRow('slot_changes', id, at)),
  ...(run === null ? [] : [deletedRow('program_runs', run.id, at)]),
  deletedRow('programs', program.id, at),
];

export function createProgramWritesService(deps: ProgramWritesDeps): ProgramWritesService {
  const { scope, repository } = deps;
  return {
    create: (userId, input) =>
      scope(userId, async (trx) => {
        const id = input.document.id;
        if ((await repository.get(trx, id)) !== null) throw new ProgramIdTakenError();
        const document = documentWith(input.document, id);
        const at = writeMoment(deps.now);
        const data = ROW_DATA.programs.parse({
          name: input.document.name,
          document,
          original: null,
        });
        await writeThrough(deps.writer, trx, userId, [liveRow('programs', id, at, data)]);
        const parts = await repository.get(trx, id);
        if (parts === null) throw new Error('A new program was not stored');
        return programResourceOf(deps.planLoads, trx, parts);
      }),
    change: (userId, id, change) =>
      scope(userId, async (trx) => {
        const current = await repository.get(trx, id);
        if (current === null) return null;
        const at = momentAfter(deps, current);
        const name = change.document?.name ?? change.name ?? current.program.data.name;
        const saved = current.program.data.document;
        const document =
          change.document !== undefined
            ? documentWith(programWithFreshPercentOf(saved, change.document), id, name)
            : documentWith(saved, id, name);
        const data = ROW_DATA.programs.parse({
          ...current.program.data,
          name,
          document,
        });
        await writeThrough(deps.writer, trx, userId, [
          liveRow('programs', id, at, data),
          ...editedRows(current, change, at),
        ]);
        const changed = await repository.get(trx, id);
        return changed === null ? null : programResourceOf(deps.planLoads, trx, changed);
      }),
    remove: (userId, id) =>
      scope(userId, async (trx) => {
        const current = await repository.get(trx, id);
        if (current === null) return false;
        refuseFollowed(current);
        await writeThrough(
          deps.writer,
          trx,
          userId,
          deletedRows(current, momentAfter(deps, current)),
        );
        return true;
      }),
  };
}

/** Raised when a new program reuses the id of a live one. */
export class ProgramIdTakenError extends Error {
  constructor() {
    super('A program with this id exists');
    this.name = 'ProgramIdTakenError';
  }
}
