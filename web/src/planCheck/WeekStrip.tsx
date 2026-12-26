import type { PlanCheck } from '../api/types';
import { formatNumber } from '../lib/format';
import { cn } from '../ui/cn';
import { SectionCard } from '../ui/States';
import { setsText, STATUS_WORD } from './checkText';
import { inSentence, t } from '../text/text';

const DOT = { bad: 'bg-rd', warn: 'bg-am', ok: 'bg-gr' } as const;
const dotOf = (tone: string) => DOT[tone as keyof typeof DOT] ?? 'bg-line-strong';

/** The weeks side by side, each a bar as tall as its sets; the picked one is the week below. */
export function WeekStrip({
  weeks,
  picked,
  onPick,
}: {
  weeks: PlanCheck['weeks'];
  picked: number;
  onPick: (week: number) => void;
}) {
  const most = Math.max(1, ...weeks.map((week) => week.sets));
  const hasLighter = weeks.some((week) => week.kind !== 'normal');
  return (
    <SectionCard
      title={t('Weeks')}
      description={t('Sets in each week. Pick one to see its numbers below.')}
    >
      <div
        role="group"
        aria-label={t('Weeks')}
        className="scrollbar-thin flex overflow-x-auto pb-1"
      >
        {weeks.map(({ week_number: number, sets, kind, status }) => {
          const { word, tone } = STATUS_WORD[status];
          const isPicked = number === picked;
          const about = { number, sets: setsText(sets), status: inSentence(word) };
          const said =
            kind === 'normal'
              ? t('Week {number}: {sets}, {status}', about)
              : t('Week {number}: {sets}, {status}, a lighter week', about);
          return (
            <button
              key={number}
              type="button"
              aria-pressed={isPicked}
              aria-label={said}
              title={said}
              className={cn(
                'flex w-11 shrink-0 flex-col items-center gap-1 rounded-control py-1.5 text-xs tabular-nums hover:bg-hover',
                isPicked ? 'bg-hover font-semibold text-tx' : 'text-mu',
              )}
              onClick={() => onPick(number)}
            >
              {formatNumber(sets, 0)}
              <span className="flex h-14 items-end" aria-hidden>
                <span
                  className={cn('w-4 rounded-t-[3px] bg-ac', kind !== 'normal' && 'opacity-40')}
                  style={{ height: `${Math.max(4, (sets / most) * 100)}%` }}
                />
              </span>
              <span>{t('W{week}', { week: number })}</span>
              <span className={cn('h-1.5 w-1.5 rounded-full', dotOf(tone))} aria-hidden />
            </button>
          );
        })}
      </div>
      {hasLighter && <p className="mt-1 text-xs text-mu">{t('Pale bars are lighter weeks.')}</p>}
    </SectionCard>
  );
}
