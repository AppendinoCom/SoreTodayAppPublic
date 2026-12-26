import { instantNow } from '../../db/row-writer.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import { rowsToBackup } from '../../engine/backup/rows-to-backup.js';
import { rekeyPlan, shareIdPrefix } from '../../engine/plan-file/plan-copy.js';
import type { PlanFile } from '../../engine/plan-file/plan-file.js';
import {
  NothingToPlanError,
  programPlan,
  routinesPlan,
} from '../../engine/plan-file/plan-of-backup.js';
import {
  planExerciseIds,
  summarizePlan,
  type PlanSummary,
} from '../../engine/plan-file/plan-summary.js';
import { ApiError } from '../../plugins/api-error.js';
import type { ShareRow, ShareSource, SharesRepository } from './shares.repository.js';

/** A share as its owner sees it. */
export interface ShareResource {
  id: string;
  slug: string;
  /** The public page: `<web>/p/<slug>`. */
  url: string;
  kind: 'program' | 'routines';
  source: { program_id: string | null; routine_ids: string[]; folder_id: string | null };
  name: string;
  author_name: string | null;
  listed: boolean;
  summary: PlanSummary;
  created_at: string;
  updated_at: string;
}

/** What to share: exactly one of the three. */
export interface ShareSourceInput {
  program_id?: string | undefined;
  routine_ids?: string[] | undefined;
  folder_id?: string | undefined;
}

export interface NewShare {
  source: ShareSourceInput;
  name?: string | undefined;
  author_name?: string | null | undefined;
  listed?: boolean | undefined;
}

export interface ShareChangeInput {
  name?: string | undefined;
  author_name?: string | null | undefined;
  listed?: boolean | undefined;
}

export interface SharesService {
  create(userId: string, input: NewShare): Promise<ShareResource>;
  list(userId: string): Promise<ShareResource[]>;
  change(userId: string, id: string, change: ShareChangeInput): Promise<ShareResource | null>;
  /** Takes the snapshot again from what it was made of. */
  refresh(userId: string, id: string): Promise<ShareResource | null>;
  revoke(userId: string, id: string): Promise<boolean>;
}

export interface SharesDeps {
  scope: UserScope;
  repository: SharesRepository;
  /** What the exercises of `ids` train first, from the lifter's own or the library. */
  primaryMuscles: (trx: UserTransaction, ids: readonly string[]) => Promise<Map<string, string[]>>;
  now: () => Date;
  newId: () => string;
  newSlug: () => string;
  webUrl: string;
  /** The lifter's display name, the author of a link made without one (the app's). */
  displayName: (trx: UserTransaction, userId: string) => Promise<string | null>;
}

function sourceOf(input: ShareSourceInput): ShareSource {
  const given = [input.program_id, input.routine_ids, input.folder_id].filter(
    (value) => value !== undefined,
  );
  if (given.length !== 1)
    throw new ApiError(
      400,
      'invalid_share_source',
      'Name exactly one of program_id, routine_ids or folder_id',
    );
  if (input.program_id !== undefined) return { program: input.program_id };
  if (input.folder_id !== undefined) return { folder: input.folder_id };
  return { routines: [...new Set(input.routine_ids)] };
}

export function shareUrl(webUrl: string, slug: string): string {
  return `${webUrl}/p/${slug}`;
}

export function resourceOf(row: ShareRow, webUrl: string): ShareResource {
  const source = row.source;
  return {
    id: row.id,
    slug: row.slug,
    url: shareUrl(webUrl, row.slug),
    kind: row.kind,
    source: {
      program_id: 'program' in source ? source.program : null,
      routine_ids: 'routines' in source ? source.routines : [],
      folder_id: 'folder' in source ? source.folder : null,
    },
    name: row.name,
    author_name: row.author_name,
    listed: row.listed,
    summary: row.summary as PlanSummary,
    created_at: row.created_at,
    updated_at: row.updated_at,
  };
}

/** Runs `work`, turning a plan of nothing into the given refusal. */
async function refusingNothing<T>(work: () => Promise<T>, refusal: ApiError): Promise<T> {
  try {
    return await work();
  } catch (error) {
    if (error instanceof NothingToPlanError) throw refusal;
    throw error;
  }
}

/** The plan of `source` out of the lifter's rows, under the share's ids and name. */
async function snapshot(
  deps: SharesDeps,
  trx: UserTransaction,
  source: ShareSource,
  slug: string,
  name: string | undefined,
): Promise<{ plan: PlanFile; summary: PlanSummary }> {
  const at = instantNow(deps.now);
  const backup = rowsToBackup(await deps.repository.planRows(trx), at);
  const plan =
    'program' in source
      ? programPlan(backup, source.program, at)
      : routinesPlan(
          backup,
          'folder' in source ? { folderId: source.folder } : { routineIds: source.routines },
          at,
        );
  const named = rekeyPlan(
    { ...plan, name: name ?? plan.name ?? `${plan.routines?.length ?? 0} routines` },
    shareIdPrefix(slug),
  );
  const muscles = await deps.primaryMuscles(trx, planExerciseIds(named));
  const summary = summarizePlan(named, (id) => muscles.get(id) ?? []);
  return { plan: named, summary };
}

const authorOf = (value: string | null | undefined): string | null | undefined =>
  value === undefined ? undefined : value === null || value.trim() === '' ? null : value.trim();

function createShare(deps: SharesDeps, userId: string, input: NewShare): Promise<ShareResource> {
  return deps.scope(userId, async (trx) => {
    const source = sourceOf(input.source);
    const slug = deps.newSlug();
    const { plan, summary } = await refusingNothing(
      () => snapshot(deps, trx, source, slug, input.name),
      new ApiError(404, 'not_found', 'Nothing to share: no such program, routine or folder'),
    );
    const at = instantNow(deps.now);
    const row: ShareRow = {
      id: deps.newId(),
      user_id: userId,
      slug,
      kind: plan.kind,
      source,
      name: plan.name ?? '',
      // Left out (the app sends none): the lifter's name. `null` or empty: no name.
      author_name:
        input.author_name === undefined
          ? (authorOf(await deps.displayName(trx, userId)) ?? null)
          : (authorOf(input.author_name) ?? null),
      listed: input.listed ?? false,
      plan,
      summary,
      created_at: at,
      updated_at: at,
    };
    await deps.repository.insert(trx, row);
    return resourceOf(row, deps.webUrl);
  });
}

export function createSharesService(deps: SharesDeps): SharesService {
  const { scope, repository, webUrl } = deps;
  const resource = (row: ShareRow) => resourceOf(row, webUrl);
  return {
    create: (userId, input) => createShare(deps, userId, input),
    list: (userId) => scope(userId, async (trx) => (await repository.list(trx)).map(resource)),
    change: (userId, id, change) =>
      scope(userId, async (trx) => {
        const row = await repository.get(trx, id);
        if (row === null) return null;
        const author = authorOf(change.author_name);
        const name = change.name?.trim();
        const plan = name === undefined ? undefined : { ...(row.plan as PlanFile), name };
        await repository.update(trx, id, {
          ...(name === undefined ? {} : { name, plan }),
          ...(author === undefined ? {} : { author_name: author }),
          ...(change.listed === undefined ? {} : { listed: change.listed }),
        });
        const changed = await repository.get(trx, id);
        return changed === null ? null : resource(changed);
      }),
    refresh: (userId, id) =>
      scope(userId, async (trx) => {
        const row = await repository.get(trx, id);
        if (row === null) return null;
        const { plan, summary } = await refusingNothing(
          () => snapshot(deps, trx, row.source, row.slug, row.name),
          new ApiError(
            409,
            'share_source_gone',
            'What this link was made of is no longer there; revoke it or share again',
          ),
        );
        await repository.update(trx, id, { plan, summary, updated_at: instantNow(deps.now) });
        const refreshed = await repository.get(trx, id);
        return refreshed === null ? null : resource(refreshed);
      }),
    revoke: (userId, id) => scope(userId, (trx) => repository.remove(trx, id)),
  };
}
