import type { ReactNode } from 'react';
import { cn } from './cn';

/**
 * A section of a desktop page whose table or rows start right under its heading: the title, a
 * quiet meta and actions on one line with a hairline below. No frame: the content lies on the
 * page. `SectionCard` is the same with room above its content, and the app's card on the phone.
 */
export function Section({
  title,
  meta,
  actions,
  children,
  className,
}: {
  title: string;
  meta?: ReactNode;
  actions?: ReactNode;
  children: ReactNode;
  className?: string | undefined;
}) {
  return (
    <section className={cn('min-w-0', className)} aria-label={title}>
      <header className="flex min-h-9 items-center gap-2.5 border-b border-line pb-2">
        <h2 className="min-w-0 text-section-title [overflow-wrap:anywhere]">{title}</h2>
        {/* Gives way first; only then a long title takes another line. */}
        {meta && <span className="min-w-0 shrink-[999] truncate text-[13px] text-mu">{meta}</span>}
        {actions && <div className="ml-auto flex shrink-0 items-center gap-2">{actions}</div>}
      </header>
      {children}
    </section>
  );
}
