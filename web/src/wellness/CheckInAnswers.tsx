import type { WellnessDay } from '../api/types';
import { cn } from '../ui/cn';
import { t } from '../text/text';

const STEPS = [1, 2, 3, 4, 5] as const;

function Answer({ label, value }: { label: string; value: number }) {
  return (
    <li className="grid grid-cols-[4.5rem_minmax(0,1fr)_2rem] items-center gap-3 border-b border-line py-2 text-sm">
      <span>{label}</span>
      <span className="flex gap-1" aria-hidden>
        {STEPS.map((step) => (
          <span
            key={step}
            className={cn('h-1.5 flex-1 rounded-full', step <= value ? 'bg-ac' : 'bg-seg')}
          />
        ))}
      </span>
      <span className="text-right tabular-nums text-mu">{value}/5</span>
    </li>
  );
}

/** What the lifter answered that morning. */
export function CheckInAnswers({ answers }: { answers: NonNullable<WellnessDay['check_in']> }) {
  return (
    <ul>
      <Answer label={t('Soreness')} value={answers.soreness} />
      <Answer label={t('Rested')} value={answers.rested} />
      <Answer label={t('Stress')} value={answers.stress} />
    </ul>
  );
}
