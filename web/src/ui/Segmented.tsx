import { cn } from './cn';

export interface SegmentOption<T extends string> {
  value: T;
  label: string;
}

/**
 * The app's segmented picker: a grey track with the picked segment raised on it. On the desktop
 * the options are words and the picked one is underlined (DESIGN_STANDARDS.md §3).
 */
export function Segmented<T extends string>({
  options,
  value,
  onChange,
  className,
}: {
  options: readonly SegmentOption<T>[];
  value: T;
  onChange: (value: T) => void;
  className?: string | undefined;
}) {
  return (
    <div
      className={cn(
        'flex rounded-[12px] bg-seg p-[3px] lg:flex-wrap lg:gap-x-5 lg:rounded-none lg:bg-transparent lg:p-0',
        className,
      )}
      role="tablist"
    >
      {options.map((option) => {
        const active = option.value === value;
        return (
          <button
            key={option.value}
            type="button"
            role="tab"
            aria-selected={active}
            className={cn(
              'min-w-0 flex-1 rounded-[9px] px-2 py-1.5 text-[13px] font-medium transition-colors',
              'lg:flex-none lg:rounded-none lg:border-b-2 lg:bg-transparent lg:px-0 lg:py-1 lg:font-medium lg:shadow-none',
              active
                ? 'bg-sega font-semibold text-tx shadow-[var(--shadow-card)] lg:border-tx'
                : 'text-mu hover:text-tx lg:border-transparent',
            )}
            onClick={() => !active && onChange(option.value)}
          >
            <span className="block truncate">{option.label}</span>
          </button>
        );
      })}
    </div>
  );
}
