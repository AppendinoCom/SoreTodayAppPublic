import { useEffect, useRef } from 'react';
import { Link, Outlet, useLocation } from 'react-router-dom';
import { cn } from '../ui/cn';
import { activeNavId, type NavId } from './shell/nav';
import { t } from '../text/text';

const TABS: readonly { id: NavId; to: string; label: string }[] = [
  { id: 'programs', to: '/workouts/programs', label: t('Programs') },
  { id: 'routines', to: '/workouts/routines', label: t('Routines') },
  { id: 'plan', to: '/workouts/plan', label: t('Weekly plan') },
  { id: 'shared', to: '/workouts/shared', label: t('Shared') },
];

/** Below `lg` the sections as a switch; on the desktop the side panel lists them. */
export function WorkoutsLayout() {
  const { pathname, search } = useLocation();
  const active = activeNavId(pathname, search);
  const open = useRef<HTMLAnchorElement>(null);
  useEffect(() => open.current?.scrollIntoView({ block: 'nearest', inline: 'nearest' }), [active]);
  return (
    <>
      {/* Where the words are long the switch is wider than a phone and moves under the finger. */}
      <nav
        className="mb-5 flex max-w-lg overflow-x-auto rounded-[12px] bg-seg p-[3px] [scrollbar-width:none] lg:hidden"
        aria-label={t('Workouts sections')}
      >
        {TABS.map((tab) => (
          <Link
            key={tab.to}
            ref={tab.id === active ? open : undefined}
            to={tab.to}
            aria-current={tab.id === active ? 'page' : undefined}
            className={cn(
              'flex-auto whitespace-nowrap rounded-[9px] px-2 py-1.5 text-center text-[13px] font-medium transition-all sm:flex-1',
              tab.id === active
                ? 'bg-sega font-semibold text-tx shadow-[var(--shadow-card)]'
                : 'text-mu hover:text-tx',
            )}
          >
            {tab.label}
          </Link>
        ))}
      </nav>
      <Outlet />
    </>
  );
}
