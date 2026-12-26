import { useState, type ReactNode } from 'react';
import { t } from '../text/text';

/** The first `shown` rows of a long list and the link that opens the rest of it. */
export function useCut<T>(
  rows: readonly T[],
  shown: number,
  /** A row that has to be among them, by its index: opens the whole list when it is not. */
  reach = -1,
): { rows: readonly T[]; more: ReactNode } {
  const [picked, setPicked] = useState<{ showsAll: boolean; reach: number } | null>(null);
  // The reader's own choice holds until another row is asked for.
  const showsAll = picked?.reach === reach ? picked.showsAll : reach >= shown;
  if (rows.length <= shown) return { rows, more: null };
  return {
    rows: showsAll ? rows : rows.slice(0, shown),
    more: (
      <button
        type="button"
        className="link mt-2 text-[13px]"
        onClick={() => setPicked({ showsAll: !showsAll, reach })}
      >
        {showsAll ? t('Show fewer') : t('Show all {count}', { count: rows.length })}
      </button>
    ),
  };
}
