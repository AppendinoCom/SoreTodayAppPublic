import { sql, type RawBuilder } from 'kysely';
import { PARENTS, type Collection } from '../../engine/sync/collections.js';

/** `app.<collection>`; collection names are a closed list, never user input. */
export function table(collection: Collection): RawBuilder<unknown> {
  return sql.table(`app.${collection}`);
}

/** The column of a row of `child` that holds its parent's id. */
function refColumn(child: Collection): string {
  const link = PARENTS[child];
  if (link === undefined) throw new Error(`${child} has no parent`);
  return link.ref;
}

/**
 * True for a row of `collection` (aliased `alias`) that hangs under a deleted row. Such a row is
 * kept as it is, but devices see it as deleted until its ancestor comes back.
 */
export function hiddenUnder(collection: Collection, alias: string, depth = 0): RawBuilder<boolean> {
  const link = PARENTS[collection];
  if (link === undefined) return sql<boolean>`false`;
  const parent = `p${depth}`;
  return sql<boolean>`exists (
    select 1 from ${table(link.collection)} as ${sql.raw(parent)}
    where ${sql.ref(`${parent}.user_id`)} = ${sql.ref(`${alias}.user_id`)}
      and ${sql.ref(`${parent}.id`)} = ${sql.ref(`${alias}.${link.ref}`)}
      and (${sql.ref(`${parent}.deleted_at`)} is not null
        or ${hiddenUnder(link.collection, parent, depth + 1)})
  )`;
}

/**
 * The ids of the rows at the end of `path` that hang under the rows `rootIds` (of the collection
 * the path starts below). With `liveOnly` every row on the way must be live.
 */
export function idsAlong(
  userId: string,
  path: readonly Collection[],
  rootIds: readonly string[],
  liveOnly: boolean,
): RawBuilder<string> {
  let ids: RawBuilder<unknown> = sql`select unnest(${[...rootIds]}::text[])`;
  for (const step of path) {
    const live = liveOnly ? sql`and deleted_at is null` : sql``;
    ids = sql`select id from ${table(step)}
      where user_id = ${userId} and ${sql.ref(refColumn(step))} in (${ids}) ${live}`;
  }
  return ids as RawBuilder<string>;
}

/**
 * For each of `rootIds`, the latest moment something live under it along `path` was written:
 * rows `root_id`, `newest`.
 */
export function newestAlong(
  userId: string,
  path: readonly Collection[],
  rootIds: readonly string[],
): RawBuilder<{ root_id: string; newest: string }> {
  const [first, ...rest] = path;
  if (first === undefined) throw new Error('empty path');
  // Walk down keeping the root's id next to every row.
  let rows: RawBuilder<unknown> = sql`select ${sql.ref(refColumn(first))} as root_id, id, updated_at
    from ${table(first)}
    where user_id = ${userId} and deleted_at is null
      and ${sql.ref(refColumn(first))} = any(${[...rootIds]}::text[])`;
  for (const step of rest) {
    rows = sql`select up.root_id, c.id, c.updated_at
      from ${table(step)} as c join (${rows}) as up on c.${sql.ref(refColumn(step))} = up.id
      where c.user_id = ${userId} and c.deleted_at is null`;
  }
  return sql`select root_id, max(updated_at) as newest from (${rows}) as d group by root_id`;
}
