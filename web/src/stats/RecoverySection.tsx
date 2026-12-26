import { Link } from 'react-router-dom';
import type { MusclesOverTime } from '../api/types';
import { Section } from '../ui/Section';
import { Status } from '../ui/Status';
import { musclePath } from './opens';
import { usePeriod } from './useStats';
import { muscleName, recoveryText } from './words';
import { t } from '../text/text';

const RESTING = 5;

const LINE = 'flex items-baseline justify-between gap-3 border-b border-line py-2 text-sm';

/** The muscles that still recover right now, the most tired first, as the server works them out. */
export function RecoverySection({
  muscles,
  title = t('Recovery'),
}: {
  muscles: MusclesOverTime['muscles'];
  title?: string;
}) {
  const { link } = usePeriod();
  const tired = muscles
    .map((entry) => ({ ...entry, state: recoveryText(entry.recovery) }))
    .filter((entry) => entry.state.tone !== 'ok')
    .sort((a, b) => a.recovery.freshness - b.recovery.freshness);
  return (
    <Section
      title={title}
      actions={
        <Link to={link('/progress/muscles')} className="link text-[13px]">
          {t('All muscles')}
        </Link>
      }
    >
      {tired.length === 0 ? (
        <p className="py-2.5 text-sm">
          <Status tone="ok">{t('Everything is fresh')}</Status>
        </p>
      ) : (
        <ul>
          {tired.slice(0, RESTING).map((entry) => (
            <li key={entry.muscle} className={LINE}>
              <Link
                to={link(musclePath(entry.muscle))}
                className="min-w-0 truncate hover:underline"
              >
                {muscleName(entry.muscle)}
              </Link>
              <Status tone={entry.state.tone} className="shrink-0 tabular-nums">
                {entry.state.label}
              </Status>
            </li>
          ))}
          {tired.length > RESTING && (
            <li className={LINE}>
              {t(
                '{count, plural, one{{count} more muscle recovering} other{{count} more muscles recovering}}',
                { count: tired.length - RESTING },
              )}
            </li>
          )}
        </ul>
      )}
    </Section>
  );
}
