import { Link, useLocation } from 'react-router-dom';
import { cn } from '../ui/cn';
import { usePeriod } from './useStats';
import { t } from '../text/text';

/** The parts of Progress the side panel does not list. */
export const PROGRESS_PARTS = [
  { to: '/progress', label: t('Overview') },
  { to: '/progress/muscles', label: t('Muscles') },
  { to: '/progress/activity', label: t('Activity') },
  { to: '/progress/cardio', label: t('Cardio') },
  { to: '/progress/records', label: t('Records') },
] as const;

const isCurrent = (path: string, to: string) =>
  to === '/progress' ? path === to : path === to || path.startsWith(`${to}/`);

/** Words over the page that lead to the parts of Progress and keep the period. */
export function ProgressTabs({ className }: { className?: string }) {
  const { pathname } = useLocation();
  const { link } = usePeriod();
  return (
    <nav
      aria-label={t('Parts of progress')}
      className={cn(
        'flex min-w-0 max-w-full gap-5 overflow-x-auto [scrollbar-width:none] max-lg:w-full max-lg:border-b max-lg:border-line',
        className,
      )}
    >
      {PROGRESS_PARTS.map((part) => {
        const active = isCurrent(pathname, part.to);
        return (
          <Link
            key={part.to}
            to={link(part.to)}
            aria-current={active ? 'page' : undefined}
            className={cn(
              'shrink-0 border-b-2 py-1 text-[13px] font-medium max-lg:pb-2',
              active ? 'border-tx text-tx' : 'border-transparent text-mu hover:text-tx',
            )}
          >
            {part.label}
          </Link>
        );
      })}
    </nav>
  );
}
