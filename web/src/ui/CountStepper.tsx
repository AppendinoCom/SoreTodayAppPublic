import { Minus, Plus } from 'lucide-react';
import type { ReactNode } from 'react';
import { t } from '../text/text';

/** How many of something: − ×2 +, with the ends of the range switched off. */
export function CountStepper({
  value,
  min = 1,
  max,
  label,
  mark = '×',
  onChange,
}: {
  value: number;
  min?: number;
  max: number;
  /** What is counted, for a screen reader: "How many of 16 kg". */
  label: string;
  /** Before the number; nothing where the words beside it say it. */
  mark?: string;
  onChange: (value: number) => void;
}) {
  const button = (name: string, icon: ReactNode, next: number) => (
    <button
      type="button"
      className="btn btn-ghost p-1.5 max-lg:p-2.5"
      aria-label={`${name}: ${label}`}
      title={name}
      disabled={next < min || next > max}
      onClick={() => onChange(next)}
    >
      {icon}
    </button>
  );
  return (
    <span role="group" aria-label={label} className="inline-flex shrink-0 items-center">
      {button(t('Fewer'), <Minus size={13} />, value - 1)}
      <span className="w-7 text-center tabular-nums" aria-live="polite">
        {mark}
        {value}
      </span>
      {button(t('More'), <Plus size={13} />, value + 1)}
    </span>
  );
}
