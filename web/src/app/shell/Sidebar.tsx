import { LogOut, Moon, Search, Sun } from 'lucide-react';
import type { ReactNode } from 'react';
import { Link, useLocation } from 'react-router-dom';
import { useAuth } from '../../auth/AuthProvider';
import { useSignOut } from '../../auth/useSignOut';
import { hostedWeb } from '../../hosted';
import { useInstance } from '../../instance/useInstance';
import { cn } from '../../ui/cn';
import type { AnyIcon } from '../../ui/drawnIcon';
import { useTheme } from '../ThemeProvider';
import { activeNavId, type NavGroup, type NavId, type NavItem } from './nav';
import { SettingsIcon, SyncIcon } from './navIcons';
import { t, tc } from '../../text/text';

/** Items carry the full text colour, a group's heading the muted one: that tells them apart. */
const ITEM =
  'group flex items-center gap-2.5 rounded-[7px] px-[9px] py-[5px] text-[14px] text-tx transition-colors';
const itemTone = (active: boolean) =>
  active ? 'bg-raised font-medium ring-1 ring-line-strong' : 'hover:bg-hover';

/** Quieter than the word beside it, until the item is pointed at or open. */
function ItemIcon({ icon: Icon, active }: { icon: AnyIcon; active: boolean }) {
  return (
    <Icon
      size={18}
      className={cn('shrink-0 transition-colors', !active && 'text-mu group-hover:text-tx')}
    />
  );
}

function NavLinkRow({ item, active }: { item: NavItem; active: boolean }) {
  const { activeClient, setActiveClient } = useAuth();
  return (
    <Link
      to={item.to}
      aria-current={active ? 'page' : undefined}
      // Coaching is the coach's own page: opening it ends acting for a client.
      onClick={() => item.id === 'coaching' && activeClient && setActiveClient(null)}
      className={cn(ITEM, itemTone(active))}
    >
      <ItemIcon icon={item.icon} active={active} />
      <span className="min-w-0 flex-1 truncate">{item.label}</span>
      {item.count !== undefined && (
        <span
          className="text-xs font-normal tabular-nums text-mu"
          aria-label={t('{count, plural, one{{count} unread} other{{count} unread}}', {
            count: item.count,
          })}
        >
          {item.count}
        </span>
      )}
    </Link>
  );
}

const isMac = () => typeof navigator !== 'undefined' && /mac|iphone|ipad/i.test(navigator.platform);

function FindButton({ onOpen }: { onOpen: () => void }) {
  return (
    <button
      type="button"
      onClick={onOpen}
      className="mb-5 flex w-full items-center gap-2 rounded-control border border-line-strong bg-raised px-[9px] py-1.5 text-[13px] text-mu transition-colors hover:text-tx"
    >
      <Search size={14} className="shrink-0" />
      <span className="flex-1 truncate text-left">{t('Search')}</span>
      <kbd className="font-mono text-[11px] text-mu">{isMac() ? '⌘K' : t('Ctrl K')}</kbd>
    </button>
  );
}

/** The server's name and its source code (AGPL-3.0 §13), from `GET /v1/instance`. */
function ServerLine() {
  const instance = useInstance().data;
  if (!instance) return null;
  return (
    <p className="truncate px-[9px] pt-2 text-[11px] text-mu" title={instance.name}>
      {instance.name}
      {instance.urls.source && (
        <>
          {' · '}
          <a
            href={instance.urls.source}
            target="_blank"
            rel="noreferrer"
            className="hover:text-tx hover:underline"
          >
            {tc('code', 'Source')}
          </a>
        </>
      )}
    </p>
  );
}

function IconAction({
  label,
  onClick,
  children,
}: {
  label: string;
  onClick: () => void;
  children: ReactNode;
}) {
  return (
    <button
      type="button"
      className="btn btn-ghost btn-icon"
      aria-label={label}
      title={label}
      onClick={onClick}
    >
      {children}
    </button>
  );
}

function Account({ active, showSettings }: { active: NavId | null; showSettings: boolean }) {
  const { user } = useAuth();
  const { signOut, question } = useSignOut();
  const { theme, toggle } = useTheme();
  const email = user?.email ?? t('Signed in');
  return (
    <div className="mt-auto border-t border-line pt-2">
      {showSettings && (
        <nav aria-label={t('Account')} className="mb-1.5 flex flex-col gap-0.5">
          <Link to="/profile" className={cn(ITEM, itemTone(active === 'settings'))}>
            <ItemIcon icon={SettingsIcon} active={active === 'settings'} />
            {t('Settings')}
          </Link>
          <Link to="/profile/sync" className={cn(ITEM, itemTone(active === 'sync'))}>
            <ItemIcon icon={SyncIcon} active={active === 'sync'} />
            {t('Sync')}
          </Link>
        </nav>
      )}
      <div className="flex items-center gap-1 px-[9px]">
        <span className="min-w-0 flex-1 truncate text-xs text-mu" title={email}>
          {email}
        </span>
        <IconAction label={theme === 'dark' ? t('Light theme') : t('Dark theme')} onClick={toggle}>
          {theme === 'dark' ? <Sun size={15} /> : <Moon size={15} />}
        </IconAction>
        <IconAction label={t('Sign out')} onClick={signOut}>
          <LogOut size={15} />
        </IconAction>
      </div>
      {question}
      <ServerLine />
    </div>
  );
}

/** The desktop side panel: find, the grouped navigation, the account at the bottom. */
export function Sidebar({
  groups,
  showSettings,
  onFind,
}: {
  groups: readonly NavGroup[];
  showSettings: boolean;
  onFind: () => void;
}) {
  const { pathname, search } = useLocation();
  const active = activeNavId(pathname, search, hostedWeb.pages);
  return (
    <aside className="scrollbar-thin sticky top-0 hidden h-screen flex-col overflow-y-auto border-r border-line bg-side px-2.5 pb-3 pt-3.5 lg:flex">
      <Link to="/" className="mb-3 flex items-center gap-2 px-2 py-1">
        <img src="/brand-mark.png" alt="" className="h-6 w-6 shrink-0 object-contain" />
        <span className="font-semibold tracking-[-0.01em]">Sore Today</span>
      </Link>
      <FindButton onOpen={onFind} />
      {groups.map((group) => (
        <nav key={group.label} aria-label={group.label} className="mb-5 flex flex-col gap-0.5">
          <p className="px-[9px] pb-1 text-th text-mu">{group.label}</p>
          {group.items.map((item) => (
            <NavLinkRow key={item.id} item={item} active={item.id === active} />
          ))}
        </nav>
      ))}
      <Account active={active} showSettings={showSettings} />
    </aside>
  );
}
