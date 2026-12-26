import { PARENTS } from './collections.js';
import { keyOf, parentsFirst, type RowKey, type RowRef, type StoredRow } from './rows.js';

/** The rows a push works on: what the server holds, changed step by step as the batch is applied. */
export class Ledger {
  private readonly rows = new Map<RowKey, StoredRow>();
  private readonly changed = new Set<RowKey>();
  private readonly resent = new Map<RowKey, RowRef>();

  constructor(stored: readonly StoredRow[]) {
    for (const row of stored) this.rows.set(keyOf(row), row);
  }

  get(ref: RowRef): StoredRow | undefined {
    return this.rows.get(keyOf(ref));
  }

  put(row: StoredRow): void {
    this.rows.set(keyOf(row), row);
    this.changed.add(keyOf(row));
  }

  /** Marks a row whose descendants every device has to get again. */
  resend(ref: RowRef): void {
    this.resent.set(keyOf(ref), { collection: ref.collection, id: ref.id });
  }

  all(): StoredRow[] {
    return [...this.rows.values()];
  }

  /** The row above `row`, `undefined` when the server has none, `null` for a row without a parent. */
  parentOf(row: StoredRow): StoredRow | undefined | null {
    const link = PARENTS[row.collection];
    if (link === undefined) return null;
    const parentId = link.ref === 'id' ? row.id : row.data[link.ref];
    if (typeof parentId !== 'string') return undefined;
    return this.get({ collection: link.collection, id: parentId });
  }

  /** Every changed row as it stands at the end, parents first. */
  writes(): StoredRow[] {
    const rows = [...this.changed].flatMap((key) => this.rows.get(key) ?? []);
    return parentsFirst(rows);
  }

  resends(): RowRef[] {
    return [...this.resent.values()];
  }
}
