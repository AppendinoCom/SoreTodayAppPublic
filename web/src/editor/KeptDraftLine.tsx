import { History } from 'lucide-react';
import { formatDateTime } from '../lib/format';
import { NoticeLine } from '../ui/NoticeLine';
import type { KeptDraft } from './useKeptDraft';
import { t } from '../text/text';

/** Offers the draft left in this browser: take it back or throw it away. */
export function KeptDraftLine<T>({ kept }: { kept: KeptDraft<T> }) {
  if (kept.offer === null) return null;
  return (
    <NoticeLine
      icon={History}
      tone="warn"
      ruled
      className="mb-4 lg:mb-0 lg:px-5 lg:py-2.5"
      data-testid="kept-draft"
      actions={
        <>
          <button type="button" className="btn btn-ghost btn-sm" onClick={kept.discard}>
            {t('Discard')}
          </button>
          <button type="button" className="btn btn-secondary btn-sm" onClick={kept.restore}>
            {t('Restore')}
          </button>
        </>
      }
    >
      {t('You left unsaved changes here on {dateTime}.', {
        dateTime: formatDateTime(kept.offer.at),
      })}
      {kept.outdated && ` ${t('What is saved has changed since then.')}`}
    </NoticeLine>
  );
}
