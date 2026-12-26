import type { ReactNode } from 'react';
import { Link, NavLink } from 'react-router-dom';
import { useAuth } from '../../auth/AuthProvider';
import { cn } from '../../ui/cn';
import { t } from '../../text/text';

/**
 * The frame of the pages anyone can open (a shared plan, the library): the product's mark, the
 * library, and the way into the portal. No sidebar: a stranger has no account here yet.
 */
export function PublicShell({ children }: { children: ReactNode }) {
  const { session } = useAuth();
  return (
    <div className="min-h-screen">
      <div className="lg:border-b lg:border-line">
        <header className="mx-auto flex max-w-5xl items-center justify-between gap-3 px-4 py-4 sm:px-6 lg:py-2.5">
          <Link to="/library" className="flex items-center gap-2.5">
            <img
              src="/brand-mark.png"
              alt=""
              className="h-9 w-9 shrink-0 object-contain lg:h-6 lg:w-6"
            />
            <span className="text-sm font-semibold">Sore Today</span>
          </Link>
          <nav className="flex items-center gap-1" aria-label="Sore Today">
            <NavLink
              to="/library"
              end
              className={({ isActive }) => cn('btn btn-ghost btn-sm', isActive && 'text-tx')}
            >
              {t('Library')}
            </NavLink>
            <Link to={session ? '/' : '/login'} className="btn btn-secondary btn-sm">
              {session ? t('Open portal') : t('Sign in')}
            </Link>
          </nav>
        </header>
      </div>
      <main id="main" className="mx-auto max-w-5xl px-4 pb-16 sm:px-6 lg:pt-7">
        {children}
      </main>
    </div>
  );
}
