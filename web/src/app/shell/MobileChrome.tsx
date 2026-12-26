import {
  CalendarDays,
  ClipboardList,
  Gauge,
  Moon,
  Search,
  Sun,
  TrendingUp,
  UserRound,
  UsersRound,
  type LucideIcon,
} from 'lucide-react';
import { Link, useLocation } from 'react-router-dom';
import { useAuth } from '../../auth/AuthProvider';
import type { AppTab } from '../../prefs/appPrefs';
import { cn } from '../../ui/cn';
import { useTheme } from '../ThemeProvider';
import { t } from '../../text/text';

/** The chrome below `lg`: the app's header and floating tab bar, unchanged by the desktop. */

const TAB_META: Record<AppTab, { to: string; label: string; icon: LucideIcon }> = {
  today: { to: '/', label: t('Today'), icon: CalendarDays },
  workouts: { to: '/workouts', label: t('Workouts'), icon: ClipboardList },
  progress: { to: '/progress', label: t('Progress'), icon: TrendingUp },
  wellness: { to: '/wellness', label: t('Wellness'), icon: Gauge },
  profile: { to: '/profile', label: t('Profile'), icon: UserRound },
};

function isTabActive(tab: AppTab, pathname: string): boolean {
  if (tab === 'today') return pathname === '/';
  return pathname === TAB_META[tab].to || pathname.startsWith(`${TAB_META[tab].to}/`);
}

function CoachingButton({ unread }: { unread: number }) {
  const { activeClient, setActiveClient } = useAuth();
  const active = useLocation().pathname.startsWith('/coaching');
  return (
    <Link
      to="/coaching"
      onClick={() => activeClient && setActiveClient(null)}
      className={cn(
        'relative grid h-9 w-9 place-items-center rounded-full transition-colors',
        active ? 'bg-acl text-acd' : 'text-mu hover:bg-seg hover:text-tx',
      )}
      aria-label={
        unread > 0
          ? t('Coaching ({unread, plural, one{{unread} unread} other{{unread} unread}})', {
              unread,
            })
          : t('Coaching')
      }
    >
      <UsersRound size={18} />
      {unread > 0 && (
        <span className="absolute right-1 top-1 h-2 w-2 rounded-full bg-rd ring-2 ring-card" />
      )}
    </Link>
  );
}

export function MobileHeader({ unread, onFind }: { unread: number; onFind: () => void }) {
  const { theme, toggle } = useTheme();
  return (
    <header className="sticky top-0 z-30 flex items-center justify-between border-b border-bd bg-card-glass px-4 py-3 backdrop-blur lg:hidden">
      <Link to="/" className="flex items-center gap-2.5 px-2">
        <img src="/brand-mark.png" alt="" className="h-10 w-10 shrink-0 object-contain" />
        <div>
          <p className="text-sm font-semibold leading-tight">Sore Today</p>
          <p className="text-[11px] text-mu">{t('Web portal')}</p>
        </div>
      </Link>
      <div className="flex items-center gap-1">
        <button
          type="button"
          className="btn btn-ghost btn-icon"
          aria-label={t('Search')}
          onClick={onFind}
        >
          <Search size={18} />
        </button>
        <CoachingButton unread={unread} />
        <button
          type="button"
          className="btn btn-ghost btn-icon"
          aria-label={t('Toggle theme')}
          onClick={toggle}
        >
          {theme === 'dark' ? <Sun size={17} /> : <Moon size={17} />}
        </button>
      </div>
    </header>
  );
}

export function MobileTabBar({ tabs }: { tabs: readonly AppTab[] }) {
  const { pathname } = useLocation();
  return (
    <nav className="fixed bottom-3 left-1/2 z-40 flex w-[calc(100%-1.5rem)] max-w-md -translate-x-1/2 items-center justify-around glass rounded-full px-1.5 py-1.5 lg:hidden">
      {tabs.map((tab) => {
        const { to, label, icon: Icon } = TAB_META[tab];
        return (
          <Link
            key={tab}
            to={to}
            className={cn(
              'flex min-w-0 flex-1 flex-col items-center gap-0.5 rounded-full px-1 py-1.5 text-[10px] font-medium transition-colors',
              isTabActive(tab, pathname) ? 'bg-acl text-acd' : 'text-mu',
            )}
          >
            <Icon size={18} />
            <span className="max-w-full truncate">{label}</span>
          </Link>
        );
      })}
    </nav>
  );
}
