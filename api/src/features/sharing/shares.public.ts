import type { Database } from '../../db/database.js';
import { decodePlanFile, type PlanFile } from '../../engine/plan-file/plan-file.js';
import { planExerciseIds, type PlanSummary } from '../../engine/plan-file/plan-summary.js';
import type { ExerciseLibrary } from '../../library/exercise-library.js';
import { ApiError } from '../../plugins/api-error.js';
import type { ShareRow, SharesRepository } from './shares.repository.js';
import { shareUrl } from './shares.service.js';
import { isSlug } from './share-slug.js';

/** What a public page shows of an exercise the plan names. */
export interface PublicExercise {
  name: string;
  primary_muscles: string[];
  secondary_muscles: string[];
  equipment: string[];
}

/** A share in the public library: what it is, without the plan itself. */
export interface PublicShareSummary {
  slug: string;
  url: string;
  kind: 'program' | 'routines';
  name: string;
  author_name: string | null;
  listed: boolean;
  summary: PlanSummary;
  created_at: string;
  updated_at: string;
}

export interface PublicShare extends PublicShareSummary {
  /** The snapshot: a plan file (format `soretoday.plan`). */
  plan: PlanFile;
  /** Every exercise the plan names, from the plan's own or the server's library. */
  exercises: Record<string, PublicExercise>;
}

export interface PublicSharesService {
  get(slug: string): Promise<PublicShare>;
  /** The plan of a share, for taking it into an account. */
  plan(slug: string): Promise<PlanFile>;
  library(query: { q?: string | undefined; cursor?: string | undefined; limit: number }): Promise<{
    shares: PublicShareSummary[];
    next_cursor: string | null;
  }>;
}

export interface PublicSharesDeps {
  db: Database;
  repository: SharesRepository;
  library: ExerciseLibrary;
  webUrl: string;
}

const gone = () => new ApiError(404, 'not_found', 'No such shared plan');

function summaryOf(row: ShareRow, webUrl: string): PublicShareSummary {
  return {
    slug: row.slug,
    url: shareUrl(webUrl, row.slug),
    kind: row.kind,
    name: row.name,
    author_name: row.author_name,
    listed: row.listed,
    summary: row.summary as PlanSummary,
    created_at: row.created_at,
    updated_at: row.updated_at,
  };
}

function exercisesOf(plan: PlanFile, library: ExerciseLibrary): Record<string, PublicExercise> {
  const own = new Map(plan.exercises.map((exercise) => [exercise.id, exercise]));
  const found: Record<string, PublicExercise> = {};
  for (const id of planExerciseIds(plan)) {
    const mine = own.get(id);
    const known = library.get(id);
    if (mine !== undefined) {
      found[id] = {
        name: mine.name,
        primary_muscles: mine.muscles ?? [],
        secondary_muscles: mine.secondaryMuscles ?? [],
        equipment: mine.equipment ?? [],
      };
    } else if (known !== undefined) {
      found[id] = {
        name: known.name,
        primary_muscles: known.primaryMuscles,
        secondary_muscles: known.secondaryMuscles,
        equipment: known.equipment,
      };
    }
  }
  return found;
}

/** `created_at|id`, base64url: where the next page of the library starts. */
const encodeCursor = (row: ShareRow): string =>
  Buffer.from(`${row.created_at}|${row.id}`).toString('base64url');

function decodeCursor(cursor: string | undefined): { createdAt: string; id: string } | null {
  if (cursor === undefined || cursor === '') return null;
  const [createdAt, id] = Buffer.from(cursor, 'base64url').toString('utf8').split('|');
  if (createdAt === undefined || id === undefined || Number.isNaN(Date.parse(createdAt)))
    throw new ApiError(400, 'invalid_cursor', 'This cursor is not one the server gave');
  if (!/^[0-9a-f-]{36}$/i.test(id))
    throw new ApiError(400, 'invalid_cursor', 'This cursor is not one the server gave');
  return { createdAt, id };
}

export function createPublicSharesService(deps: PublicSharesDeps): PublicSharesService {
  const find = async (slug: string): Promise<ShareRow> => {
    if (!isSlug(slug)) throw gone();
    const row = await deps.repository.bySlug(deps.db, slug);
    if (row === null) throw gone();
    return row;
  };
  return {
    async get(slug) {
      const row = await find(slug);
      const plan = decodePlanFile(row.plan);
      return {
        ...summaryOf(row, deps.webUrl),
        plan,
        exercises: exercisesOf(plan, deps.library),
      };
    },
    async plan(slug) {
      return decodePlanFile((await find(slug)).plan);
    },
    async library({ q, cursor, limit }) {
      const words = (q ?? '')
        .trim()
        .split(/\s+/)
        .filter((word) => word !== '')
        .slice(0, 8);
      const rows = await deps.repository.library(deps.db, {
        words,
        after: decodeCursor(cursor),
        limit: limit + 1,
      });
      const page = rows.slice(0, limit);
      const last = page.at(-1);
      return {
        shares: page.map((row) => summaryOf(row, deps.webUrl)),
        next_cursor: rows.length > limit && last !== undefined ? encodeCursor(last) : null,
      };
    },
  };
}
