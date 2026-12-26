import { useId } from 'react';
import { cn } from '../ui/cn';

const STEPS = [1, 2, 3, 4, 5] as const;

/** One question answered from 1 to 5, with what its two ends mean. */
export function RatingRow({
  label,
  question,
  ends,
  value,
  onChange,
}: {
  label: string;
  /** Said by a screen reader when the label alone is too short. */
  question?: string;
  ends: readonly [string, string];
  value: number | null;
  onChange: (value: number) => void;
}) {
  const name = useId();
  return (
    <fieldset aria-label={question ?? label} className="min-w-0">
      <legend className="mb-2 text-[15px] font-semibold lg:text-sm">{label}</legend>
      <div className="grid grid-cols-5 gap-2">
        {STEPS.map((step) => (
          <label
            key={step}
            className={cn(
              'grid h-11 cursor-pointer place-items-center rounded-field border text-[15px] font-medium tabular-nums lg:h-9 lg:rounded-control lg:text-sm',
              'has-[:focus-visible]:outline-2 has-[:focus-visible]:outline-offset-2 has-[:focus-visible]:outline-ac',
              step === value
                ? 'border-ac bg-ac text-on-accent'
                : 'border-bd hover:bg-seg lg:border-line-strong lg:hover:bg-hover',
            )}
          >
            <input
              type="radio"
              className="sr-only"
              name={name}
              value={step}
              checked={step === value}
              onChange={() => onChange(step)}
            />
            {step}
          </label>
        ))}
      </div>
      <p className="mt-1 flex justify-between text-xs text-mu" aria-hidden>
        <span>{ends[0]}</span>
        <span>{ends[1]}</span>
      </p>
    </fieldset>
  );
}
