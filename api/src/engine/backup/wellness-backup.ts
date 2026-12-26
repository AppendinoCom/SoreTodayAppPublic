import type { Collection } from '../sync/collections.js';
import type { RowData } from '../sync/rows.js';
import { hasWellnessData } from '../wellness/wellness-days.js';
import type { BackupWellnessEntry, JsonObject } from './backup-format.js';

/** A row as a pull returns it; only what the backup needs. */
interface PulledRow {
  id: string;
  deleted: boolean;
  data: Record<string, unknown> | null;
}

type Pulled = Partial<Record<Collection, PulledRow[]>>;

/** Every live row a day of `collection`, oldest first, as `{day, ...document}`. */
function entriesOf(rows: Pulled, collection: Collection, keep: (key: string) => boolean) {
  return (rows[collection] ?? [])
    .flatMap((row) => (row.deleted || row.data === null ? [] : [row.data]))
    .map((data) => {
      const document = (data['document'] ?? {}) as JsonObject;
      const kept = Object.entries(document).filter(([key]) => keep(key));
      return { day: String(data['day']), ...Object.fromEntries(kept) } as BackupWellnessEntry;
    })
    .sort((a, b) => a.day.localeCompare(b.day));
}

/**
 * The wellness days and check-ins of an account as the app's backup holds them
 * (docs/WELLNESS.md 1.7): each day's JSON with its date. The score snapshot stays out: scores are
 * computed from the restored days. A day that holds nothing else stays out with it.
 */
export function wellnessOfRows(rows: Pulled): {
  wellnessDays: BackupWellnessEntry[];
  wellnessCheckIns: BackupWellnessEntry[];
} {
  return {
    wellnessDays: entriesOf(rows, 'wellness_days', (key) => key !== 'scores').filter((entry) =>
      hasWellnessData({ ...entry, day: null }),
    ),
    wellnessCheckIns: entriesOf(rows, 'wellness_check_ins', () => true),
  };
}

/** The rows of the wellness days and check-ins of a backup; the day is each row's id. */
export function wellnessRowsOf<R>(
  backup: { wellnessDays?: BackupWellnessEntry[]; wellnessCheckIns?: BackupWellnessEntry[] },
  row: (data: RowData, id: string) => R,
): Partial<Record<Collection, R[]>> {
  const rowOf = ({ day, ...document }: BackupWellnessEntry) => row({ day, document }, day);
  return {
    wellness_days: (backup.wellnessDays ?? []).map(rowOf),
    wellness_check_ins: (backup.wellnessCheckIns ?? []).map(rowOf),
  };
}
