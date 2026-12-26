import { ZodError } from 'zod';
import { instantNow, writeThrough, type RowWriter } from '../../db/row-writer.js';
import type { UserScope } from '../../db/user-scope.js';
import { rowsToBackup } from '../../engine/backup/rows-to-backup.js';
import {
  freeId,
  isLegacyProgram,
  legacyPlan,
} from '../../engine/plan-file/legacy/legacy-program.js';
import { planToBatch, type CopyCounts } from '../../engine/plan-file/plan-copy.js';
import { decodePlanFile, PlanFileError, type PlanFile } from '../../engine/plan-file/plan-file.js';
import {
  NothingToPlanError,
  programPlan,
  routinesPlan,
} from '../../engine/plan-file/plan-of-backup.js';
import type { IncomingRow } from '../../engine/sync/rows.js';
import { rowsOfBatch } from '../../model/batch-rows.js';
import { ApiError } from '../../plugins/api-error.js';
import type { SharesRepository } from './shares.repository.js';
import type { PublicSharesService } from './shares.public.js';

/** What taking a plan in added or updated, and where it landed. */
export interface PlanImportResult extends CopyCounts {
  program_ids: string[];
  routine_ids: string[];
  folder_ids: string[];
  /** What of an old program could not be carried over one to one. */
  warnings: string[];
}

/** What a plan file is made of: one program, some routines, or a folder. */
export interface PlanFileQuery {
  program?: string | undefined;
  routines?: string[] | undefined;
  folder?: string | undefined;
}

export interface PlanImportsService {
  /** Copies a plan file into the account (the `{plan}` of `POST /v1/plan-imports`). */
  importPlan(userId: string, document: unknown): Promise<PlanImportResult>;
  /** Converts a program of SoreToday v2 and copies it into the account, always as a new one. */
  importLegacy(userId: string, document: Record<string, unknown>): Promise<PlanImportResult>;
  /** Copies the snapshot of a share into the account. */
  importShare(userId: string, slug: string): Promise<PlanImportResult>;
  /** A plan file of the lifter's own program, routines or folder, as the app writes one. */
  planFile(userId: string, query: PlanFileQuery): Promise<PlanFile>;
}

export interface PlanImportsDeps {
  scope: UserScope;
  writer: RowWriter;
  repository: SharesRepository;
  publicShares: PublicSharesService;
  now: () => Date;
}

const PLAN_REFUSALS: Record<PlanFileError['problem'], [string, string]> = {
  not_a_plan: ['not_a_plan', 'This is not a plan file of Sore Today'],
  is_backup: ['plan_is_backup', 'This is a whole backup; restore it on the Sync page instead'],
  newer_version: ['plan_newer_version', 'A newer version of Sore Today wrote this plan'],
  damaged: ['plan_damaged', 'This plan file is damaged'],
};

function readPlan(document: unknown): PlanFile {
  try {
    return decodePlanFile(document);
  } catch (error) {
    if (!(error instanceof PlanFileError)) throw error;
    const [code, title] = PLAN_REFUSALS[error.problem];
    throw new ApiError(400, code, title);
  }
}

/** The plan with its programs under ids the account does not have yet. */
function asNewPrograms(plan: PlanFile, own: readonly { id: string }[]): PlanFile {
  const taken = new Set(own.map((row) => row.id));
  return {
    ...plan,
    programs: (plan.programs ?? []).map(({ program }) => ({
      program: { ...program, id: freeId(program.id, taken) },
    })),
  };
}

const nextPlace = (rows: { data: Record<string, unknown> | null }[] | undefined): number =>
  (rows ?? []).reduce((max, row) => Math.max(max, Number(row.data?.['sort_order'] ?? -1) + 1), 0);

function incomingRows(batch: ReturnType<typeof planToBatch>['batch']): IncomingRow[] {
  try {
    return rowsOfBatch(batch);
  } catch (error) {
    if (error instanceof ZodError)
      throw new ApiError(400, 'plan_damaged', 'This plan holds data the server cannot read');
    throw error;
  }
}

export function createPlanImportsService(deps: PlanImportsDeps): PlanImportsService {
  const { scope, repository } = deps;
  const copy = (
    userId: string,
    given: PlanFile,
    more: { asNew?: boolean; warnings?: string[] } = {},
  ) =>
    scope(userId, async (trx) => {
      const rows = await repository.planRows(trx);
      const plan = more.asNew ? asNewPrograms(given, rows.programs ?? []) : given;
      const { batch, counts } = planToBatch(plan, {
        at: instantNow(deps.now),
        knownExercises: new Set((rows.exercises ?? []).map((row) => row.id)),
        routineStart: nextPlace(rows.routines),
        folderStart: nextPlace(rows.routine_folders),
      });
      await writeThrough(deps.writer, trx, userId, incomingRows(batch));
      return {
        ...counts,
        program_ids: (batch.programs ?? []).map((row) => row.id),
        routine_ids: (batch.routines ?? []).map((row) => row.id),
        folder_ids: (batch.routine_folders ?? []).map((row) => row.id),
        warnings: more.warnings ?? [],
      };
    });
  return {
    importPlan: (userId, document) => copy(userId, readPlan(document)),
    importLegacy: async (userId, document) => {
      if (!isLegacyProgram(document))
        throw new ApiError(400, 'not_a_plan', 'This is not a program of the old Sore Today');
      const { plan, warnings } = legacyPlan(document, instantNow(deps.now));
      return copy(userId, plan, { asNew: true, warnings });
    },
    importShare: async (userId, slug) => copy(userId, await deps.publicShares.plan(slug)),
    planFile: (userId, query) =>
      scope(userId, async (trx) => {
        const given = [query.program, query.routines, query.folder].filter((v) => v !== undefined);
        if (given.length !== 1)
          throw new ApiError(400, 'invalid_plan_query', 'Name one of program, routines or folder');
        const at = instantNow(deps.now);
        const backup = rowsToBackup(await repository.planRows(trx), at);
        try {
          if (query.program !== undefined) return programPlan(backup, query.program, at);
          return routinesPlan(
            backup,
            query.folder !== undefined
              ? { folderId: query.folder }
              : { routineIds: query.routines ?? [] },
            at,
          );
        } catch (error) {
          if (error instanceof NothingToPlanError)
            throw new ApiError(404, 'not_found', 'No such program, routine or folder');
          throw error;
        }
      }),
  };
}
