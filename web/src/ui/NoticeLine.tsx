import type { LucideIcon } from 'lucide-react';
import type { ReactNode } from 'react';
import { cn } from './cn';

export type NoticeTone = 'ac' | 'warn' | 'bad' | 'mu';

const ICON: Record<NoticeTone, string> = {
  ac: 'text-ac',
  warn: 'text-am',
  bad: 'text-rd',
  mu: 'text-mu',
};

/**
 * A warning, a tip or a question on a page: a small icon, a line of text and its buttons, with a
 * hairline below when it stands over other content. Never a tinted or framed box.
 */
export function NoticeLine({
  icon: Icon,
  tone = 'mu',
  actions,
  ruled = false,
  children,
  className,
  ...rest
}: {
  icon: LucideIcon;
  tone?: NoticeTone;
  actions?: ReactNode;
  /** A hairline below, for a notice over the rest of a page. */
  ruled?: boolean;
  children: ReactNode;
  className?: string | undefined;
  'data-testid'?: string;
}) {
  return (
    <div
      className={cn(
        'flex flex-wrap items-center gap-x-4 gap-y-2.5 text-body-sm',
        ruled && 'border-b border-line pb-3',
        className,
      )}
      {...rest}
    >
      <div className="flex min-w-0 flex-1 basis-64 items-start gap-2">
        <Icon size={16} className={cn('mt-0.5 shrink-0', ICON[tone])} aria-hidden />
        <div className="min-w-0">{children}</div>
      </div>
      {actions && <div className="flex flex-wrap items-center gap-2">{actions}</div>}
    </div>
  );
}
