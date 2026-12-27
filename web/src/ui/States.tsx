import { AlertTriangle, Inbox, Loader2, RefreshCw } from 'lucide-react';
import type { ReactNode } from 'react';
import { createPortal } from 'react-dom';
import { errorMessage } from './Notice';
import { useTopBarSlot } from './TopBar';
import { cn } from './cn';
import { t } from '../text/text';

export function Spinner({ className }: { className?: string | undefined }) {
  return <Loader2 className={cn('animate-spin', className ?? 'h-5 w-5')} aria-hidden />;
}

export function PageLoader({ label = t('Loading…') }: { label?: string }) {
  return (
    <div className="flex min-h-[40vh] flex-col items-center justify-center gap-3 text-mu">
      <Spinner className="h-7 w-7" />
      <p className="text-sm">{label}</p>
    </div>
  );
}

interface ErrorStateProps {
  error: unknown;
  onRetry?: (() => void) | undefined;
}

export function ErrorState({ error, onRetry }: ErrorStateProps) {
  return (
    <div
      role="alert"
      className="flex flex-col items-center gap-3 px-8 py-10 text-center lg:items-start lg:px-0 lg:py-6 lg:text-left"
    >
      <AlertTriangle size={22} className="text-rd lg:h-[18px] lg:w-[18px]" />
      <div>
        <p className="text-card-title lg:text-section-title">{t('Could not load this')}</p>
        <p className="mt-1.5 text-body-sm text-mu lg:mt-0.5">{errorMessage(error)}</p>
      </div>
      {onRetry && (
        <button type="button" className="btn btn-secondary btn-sm" onClick={onRetry}>
          <RefreshCw size={14} /> {t('Try again')}
        </button>
      )}
    </div>
  );
}

interface EmptyStateProps {
  icon?: ReactNode | undefined;
  title: string;
  body?: string | undefined;
  action?: ReactNode | undefined;
}

/**
 * What a list says while it is empty: on the phone the app's EmptyHint, on the desktop a title,
 * one line and the button where the list would begin.
 */
export function EmptyState({ icon, title, body, action }: EmptyStateProps) {
  return (
    <div className="flex flex-col items-center px-8 py-10 text-center lg:items-start lg:px-0 lg:py-6 lg:text-left">
      <div className="mb-3.5 grid h-14 w-14 place-items-center rounded-full bg-acl text-acd lg:hidden [&>svg]:h-[26px] [&>svg]:w-[26px]">
        {icon ?? <Inbox />}
      </div>
      <p className="text-card-title lg:text-section-title">{title}</p>
      {body && <p className="mt-1.5 max-w-md text-body-sm text-mu lg:mt-0.5 lg:max-w-xl">{body}</p>}
      {action && <div className="mt-2 lg:mt-3">{action}</div>}
    </div>
  );
}

interface PageHeaderProps {
  /** A line over the title in the secondary style, like the date over the app's Today. */
  overline?: string | undefined;
  /** An accent line in capitals over the title, like the program over a workout. */
  eyebrow?: string | undefined;
  title: string;
  /** The title in the desktop top bar, where the sidebar already says where you are. */
  desktopTitle?: string | undefined;
  subtitle?: string | undefined;
  /** One quiet line beside the desktop title, in place of the overline, eyebrow and subtitle. */
  desktopMeta?: string | undefined;
  actions?: ReactNode | undefined;
  back?: ReactNode | undefined;
  /** The desktop top bar never wraps: a long title is cut, and so is an action that may shrink. */
  oneLine?: boolean | undefined;
}

/** The app's TabHeader: an optional overline, the screen title, and actions on the right. */
function InlineHeader({ overline, eyebrow, title, subtitle, actions, back }: PageHeaderProps) {
  return (
    <header className="mb-5 flex flex-wrap items-end justify-between gap-4">
      <div className="min-w-0">
        {back && <div className="mb-2">{back}</div>}
        {overline && <p className="text-secondary text-mu">{overline}</p>}
        {eyebrow && <p className="eyebrow mb-1 text-acd">{eyebrow}</p>}
        <h1 className="text-screen-title break-words lg:text-page-title">{title}</h1>
        {subtitle && <p className="mt-1 max-w-2xl text-secondary text-mu">{subtitle}</p>}
      </div>
      {actions && <div className="flex flex-wrap items-center gap-2">{actions}</div>}
    </header>
  );
}

/** The desktop top bar: the way back, the title and a quiet line on one row, then the actions. */
function TopBarHeader(props: PageHeaderProps) {
  const { overline, eyebrow, title, desktopTitle, desktopMeta, actions, back, oneLine } = props;
  const quiet = desktopMeta ?? [overline, eyebrow].filter(Boolean).join(' · ');
  return (
    <header
      className={cn(
        'flex min-h-[57px] items-center gap-x-2.5 gap-y-2 px-8 py-3',
        !oneLine && 'flex-wrap',
      )}
    >
      {back && (
        <>
          <span className="shrink-0 [&_*]:text-[13px] [&_a]:text-mu [&_button]:text-mu">
            {back}
          </span>
          <span className={cn('text-li', oneLine && 'max-[1000px]:hidden')} aria-hidden>
            /
          </span>
        </>
      )}
      <h1
        className={cn('truncate text-page-title', oneLine ? 'mr-auto min-w-24' : 'min-w-0')}
        title={oneLine ? title : undefined}
      >
        {desktopTitle ?? title}
      </h1>
      {quiet && <p className="min-w-0 truncate text-[13px] text-mu">{quiet}</p>}
      {actions && (
        <div
          className={
            // On one line each action is measured beside the title, so the right ones give way.
            oneLine ? 'contents' : 'ml-auto flex shrink-0 flex-wrap items-center gap-2'
          }
        >
          {actions}
        </div>
      )}
    </header>
  );
}

/**
 * A page's header. In the portal on the desktop it fills the top bar and its subtitle opens the
 * content; elsewhere it is the app's header above the content.
 */
export function PageHeader(props: PageHeaderProps) {
  const slot = useTopBarSlot();
  if (!slot) return <InlineHeader {...props} />;
  const subtitle = props.desktopMeta === undefined ? props.subtitle : undefined;
  return (
    <>
      {createPortal(<TopBarHeader {...props} />, slot)}
      {subtitle && <p className="mb-4 max-w-3xl text-[13px] text-mu">{subtitle}</p>}
    </>
  );
}

export function SectionCard({
  title,
  description,
  actions,
  children,
  className,
}: {
  title?: ReactNode | undefined;
  description?: string | undefined;
  actions?: ReactNode | undefined;
  children: ReactNode;
  className?: string | undefined;
}) {
  return (
    <section className={cn('card p-5', className)}>
      {(title || actions) && (
        <div className="mb-4 flex flex-wrap items-start justify-between gap-3 lg:mb-3 lg:min-h-9 lg:items-center lg:border-b lg:border-line lg:pb-2">
          <div className="min-w-0">
            {title && <h2 className="text-card-title lg:text-section-title">{title}</h2>}
            {description && <p className="mt-0.5 text-secondary text-mu">{description}</p>}
          </div>
          {actions && <div className="flex flex-wrap items-center gap-2">{actions}</div>}
        </div>
      )}
      {children}
    </section>
  );
}
