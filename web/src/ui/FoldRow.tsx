import { ChevronDown } from 'lucide-react';
import type { ReactNode } from 'react';
import { cn } from './cn';

/** A row of a list that opens in place: its name, a quiet line of what is in it and a figure. */
export function FoldRow({
  title,
  summary,
  aside,
  open,
  onToggle,
  children,
}: {
  title: string;
  /** Said while it is closed; open, the content says it. */
  summary?: string | undefined;
  aside?: ReactNode;
  open: boolean;
  onToggle: () => void;
  children: ReactNode;
}) {
  return (
    <section aria-label={title} className="border-b border-divider lg:border-line">
      <h3>
        <button
          type="button"
          className="flex w-full items-start gap-2 rounded-[7px] py-2.5 text-left outline-offset-2 lg:hover:bg-hover"
          aria-expanded={open}
          onClick={onToggle}
        >
          <ChevronDown
            size={16}
            className={cn(
              'mt-0.5 shrink-0 text-mu transition-transform duration-150',
              !open && '-rotate-90',
            )}
            aria-hidden
          />
          <span className="min-w-0 flex-1">
            <span className="block text-[15px] font-medium lg:text-[13.5px]">{title}</span>
            {summary && !open && (
              <span className="mt-0.5 block truncate text-xs text-mu lg:text-[12.5px]">
                {summary}
              </span>
            )}
          </span>
          {aside && <span className="shrink-0 pr-1 text-[13px] tabular-nums text-mu">{aside}</span>}
        </button>
      </h3>
      {open && <div className="pb-4 pl-6">{children}</div>}
    </section>
  );
}
