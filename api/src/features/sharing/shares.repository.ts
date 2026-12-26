import { sql } from 'kysely';
import type { Database } from '../../db/database.js';
import type { UserTransaction } from '../../db/user-scope.js';
import type { SyncedRows } from '../../engine/backup/rows-to-backup.js';
import type { Collection } from '../../engine/sync/collections.js';
import { decodeRow } from '../../model/decode.js';

/** What a share is taken from, as stored (ADR 0004). */
export type ShareSource = { program: string } | { routines: string[] } | { folder: string };

export interface ShareRow {
  id: string;
  user_id: string;
  slug: string;
  kind: 'program' | 'routines';
  source: ShareSource;
  name: string;
  author_name: string | null;
  listed: boolean;
  plan: unknown;
  summary: unknown;
  created_at: string;
  updated_at: string;
}

export type ShareChange = Partial<
  Pick<ShareRow, 'name' | 'author_name' | 'listed' | 'plan' | 'summary' | 'updated_at'>
>;

/** A page of the public library: newest first, after a cursor. */
export interface LibraryQuery {
  /** Words that must all be in the name or the author's name, any case. */
  words: string[];
  after: { createdAt: string; id: string } | null;
  limit: number;
}

export interface SharesRepository {
  insert(trx: UserTransaction, row: ShareRow): Promise<void>;
  /** The lifter's shares, newest first. */
  list(trx: UserTransaction): Promise<ShareRow[]>;
  get(trx: UserTransaction, id: string): Promise<ShareRow | null>;
  update(trx: UserTransaction, id: string, change: ShareChange): Promise<void>;
  remove(trx: UserTransaction, id: string): Promise<boolean>;
  /** The rows a snapshot is made of: exercises, programs, routines and their folders. */
  planRows(trx: UserTransaction): Promise<SyncedRows>;
  /** A share by its slug, of any owner: public reading has no one signed in. */
  bySlug(db: Database, slug: string): Promise<ShareRow | null>;
  /** Listed shares of everyone, for the public library. */
  library(db: Database, query: LibraryQuery): Promise<ShareRow[]>;
}

const PLAN_COLLECTIONS: readonly Collection[] = [
  'exercises',
  'programs',
  'routine_folders',
  'routines',
];

const asRow = (row: Record<string, unknown>): ShareRow => row as unknown as ShareRow;

/** `%`, `_` and `\` match themselves in a LIKE pattern. */
const likeEscape = (word: string): string => word.replace(/[\\%_]/g, (c) => `\\${c}`);

/** The owner's own shares, under their row-level security. */
function ownerQueries(): Pick<SharesRepository, 'insert' | 'list' | 'get' | 'update' | 'remove'> {
  return {
    async insert(trx, row) {
      await trx
        .insertInto('plan_shares')
        .values({
          ...row,
          source: JSON.stringify(row.source),
          plan: JSON.stringify(row.plan),
          summary: JSON.stringify(row.summary),
        })
        .execute();
    },
    async list(trx) {
      const rows = await trx
        .selectFrom('plan_shares')
        .selectAll()
        .orderBy('created_at', 'desc')
        .orderBy('id')
        .execute();
      return rows.map(asRow);
    },
    async get(trx, id) {
      const row = await trx
        .selectFrom('plan_shares')
        .selectAll()
        .where('id', '=', id)
        .executeTakeFirst();
      return row === undefined ? null : asRow(row);
    },
    async update(trx, id, change) {
      const { plan, summary, ...rest } = change;
      await trx
        .updateTable('plan_shares')
        .set({
          ...rest,
          ...(plan === undefined ? {} : { plan: JSON.stringify(plan) }),
          ...(summary === undefined ? {} : { summary: JSON.stringify(summary) }),
        })
        .where('id', '=', id)
        .execute();
    },
    async remove(trx, id) {
      const result = await trx.deleteFrom('plan_shares').where('id', '=', id).executeTakeFirst();
      return Number(result.numDeletedRows) > 0;
    },
  };
}

/** The rows a snapshot is made of, and public reading of everyone's shares. */
function readingQueries(): Pick<SharesRepository, 'planRows' | 'bySlug' | 'library'> {
  return {
    async planRows(trx) {
      const rows: SyncedRows = {};
      for (const collection of PLAN_COLLECTIONS) {
        const { rows: records } = await sql<Record<string, unknown>>`
          select * from ${sql.table(`app.${collection}`)} where deleted_at is null order by id`.execute(
          trx,
        );
        rows[collection] = records.map((record) => {
          const row = decodeRow(collection, record);
          return { id: row.id, updated_at: row.updatedAt, deleted: false, data: { ...row.data } };
        });
      }
      return rows;
    },
    async bySlug(db, slug) {
      const row = await db
        .selectFrom('plan_shares')
        .selectAll()
        .where('slug', '=', slug)
        .executeTakeFirst();
      return row === undefined ? null : asRow(row);
    },
    async library(db, query) {
      let select = db.selectFrom('plan_shares').selectAll().where('listed', '=', true);
      for (const word of query.words) {
        const pattern = `%${likeEscape(foldAccents(word))}%`;
        select = select.where((eb) =>
          eb.or([
            eb(sql`translate(lower(name), ${ACCENTED}, ${PLAIN})`, 'like', pattern),
            eb(sql`translate(lower(author_name), ${ACCENTED}, ${PLAIN})`, 'like', pattern),
          ]),
        );
      }
      const after = query.after;
      if (after !== null) {
        select = select.where(
          sql<boolean>`(created_at, id) < (${after.createdAt}::timestamptz, ${after.id}::uuid)`,
        );
      }
      const rows = await select
        .orderBy('created_at', 'desc')
        .orderBy('id', 'desc')
        .limit(query.limit)
        .execute();
      return rows.map(asRow);
    },
  };
}

/**
 * Accented letters, small and capital (a database in the C locale lowers neither), and the plain
 * ones a search folds them to, so "cvicenie" finds "Cvičenie"
 * and "Müller" finds "Muller". `translate` is plain Postgres: no `unaccent` extension to install.
 */
const ACCENTED =
  'áàâäãåāăąçćčďđéèêëēėęěíìîïīįľĺłñńňóòôöõøōőŕřśšşťúùûüūůűųýÿźżžÁÀÂÄÃÅĀĂĄÇĆČĎĐÉÈÊËĒĖĘĚÍÌÎÏĪĮĽĹŁÑŃŇÓÒÔÖÕØŌŐŔŘŚŠŞŤÚÙÛÜŪŮŰŲÝŸŹŻŽ';
const PLAIN =
  'aaaaaaaaacccddeeeeeeeeiiiiiilllnnnoooooooorrssstuuuuuuuuyyzzzaaaaaaaaacccddeeeeeeeeiiiiiilllnnnoooooooorrssstuuuuuuuuyyzzz';

/** The search word as the folded columns hold it: lower case, accents off. */
export function foldAccents(word: string): string {
  return [...word.toLowerCase()]
    .map((letter) => {
      const at = ACCENTED.indexOf(letter);
      return at === -1 ? letter : PLAIN.charAt(at);
    })
    .join('');
}

export function createSharesRepository(): SharesRepository {
  return { ...ownerQueries(), ...readingQueries() };
}
