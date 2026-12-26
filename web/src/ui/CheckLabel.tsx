import type { ReactNode } from 'react';
import { cn } from './cn';

/** A tick with its words; a press anywhere on it ticks. */
export function CheckLabel({
  checked,
  onChange,
  children,
  className,
}: {
  checked: boolean;
  onChange: (checked: boolean) => void;
  children: ReactNode;
  className?: string | undefined;
}) {
  return (
    <label
      className={cn(
        'flex min-w-0 cursor-pointer items-center gap-2.5 py-1.5 text-[15px] lg:text-[13.5px]',
        className,
      )}
    >
      <input
        type="checkbox"
        className="h-4 w-4 shrink-0 accent-[var(--ac)]"
        checked={checked}
        onChange={(event) => onChange(event.target.checked)}
      />
      {children}
    </label>
  );
}
