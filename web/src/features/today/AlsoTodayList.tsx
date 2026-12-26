import { StartButton } from '../../live/start/StartButton';
import type { AlsoToday } from './homeView';
import { t } from '../../text/text';

/** What else today has, each started from here. */
export function AlsoTodayList({ items }: { items: readonly AlsoToday[] }) {
  if (items.length === 0) return null;
  return (
    <div className="mt-6">
      <h3 className="text-xs text-mu">{t('Also today')}</h3>
      <ul className="mt-1 border-t border-line">
        {items.map(({ id, title, length, start }) => (
          <li
            key={id}
            className="flex min-h-11 items-center justify-between gap-3 border-b border-line py-1.5 text-[13.5px]"
          >
            <p className="min-w-0 [overflow-wrap:anywhere]">
              <span className="font-medium">{title}</span>
              {length && <span className="text-mu"> · {length}</span>}
            </p>
            {start && (
              <StartButton
                request={start}
                label={t('Start')}
                className="btn btn-secondary btn-sm"
              />
            )}
          </li>
        ))}
      </ul>
    </div>
  );
}
