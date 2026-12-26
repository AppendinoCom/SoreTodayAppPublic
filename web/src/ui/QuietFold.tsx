import { ChevronDown } from 'lucide-react';
import { useState, type ReactNode } from 'react';
import { cn } from './cn';

/** Words one may want once: a quiet line under what they explain, which opens in place. */
export function QuietFold({
  label,
  children,
  className,
}: {
  label: string;
  children: ReactNode;
  className?: string | undefined;
}) {
  const [open, setOpen] = useState(false);
  return (
    <div className={className}>
      <button
        type="button"
        className="flex items-center gap-1 text-[13px] text-mu hover:text-tx"
        aria-expanded={open}
        onClick={() => setOpen(!open)}
      >
        {label}
        <ChevronDown
          size={14}
          className={cn('transition-transform duration-150', open && 'rotate-180')}
          aria-hidden
        />
      </button>
      {open && children}
    </div>
  );
}
