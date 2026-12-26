import { ChevronLeft, ChevronRight } from 'lucide-react';
import { useState } from 'react';
import { useSearchParams } from 'react-router-dom';
import type { ActivityYear } from '../../api/types';
import { formatDay, todayString } from '../../lib/format';
import { monthOf, monthWeeks, shiftMonth } from '../../lib/monthGrid';
import type { DaySpan } from '../../stats/opens';
import { useStats } from '../../stats/useStats';
import { cn } from '../../ui/cn';
import { monthSpan, parseDays, withDays, withoutDays } from './historyDays';
import { locale, t } from '../../text/text';
import { countOfWorkouts } from '../../text/counts';

const WEEKDAYS = [t('Mon'), t('Tue'), t('Wed'), t('Thu'), t('Fri'), t('Sat'), t('Sun')];
const monthName = new Intl.DateTimeFormat(locale(), { month: 'long' });
const monthLabel = new Intl.DateTimeFormat(locale(), { month: 'long', year: 'numeric' });
const dateOf = (month: string) => new Date(`${month}T12:00:00`);

/** The days of the history in the address, and how to narrow it to some and back. */
export function useHistoryDays() {
  const [params, setParams] = useSearchParams();
  const days = parseDays(params);
  return {
    days,
    show: (span: DaySpan) => setParams(withDays(params, span)),
    showAll: () => setParams(withoutDays),
  };
}

const isSame = (a: DaySpan | null, b: DaySpan): boolean => a?.from === b.from && a.to === b.to;

/** `This week 2 · This month 9 · In total 214`. */
export function WorkoutCounts() {
  const { data } = useStats<ActivityYear>('/v1/stats/activity', {});
  if (!data) return <p className="min-h-[1.45em]" />;
  const { week, month, total } = data.counts;
  const all = [
    [t('This week'), week],
    [t('This month'), month],
    [t('In total'), total],
  ] as const;
  return (
    <p className="flex flex-wrap gap-x-5 text-[13.5px] text-mu">
      {all.map(([label, count]) => (
        <span key={label}>
          {label} <span className="font-semibold tabular-nums text-tx">{count}</span>
        </span>
      ))}
    </p>
  );
}

function MonthHead({
  month,
  isLast,
  onTurn,
}: {
  month: string;
  isLast: boolean;
  onTurn: (months: number) => void;
}) {
  return (
    <div className="mb-2 flex items-center justify-between">
      <h2 className="text-[13.5px] font-semibold" aria-live="polite">
        {monthLabel.format(dateOf(month))}
      </h2>
      <div className="-mr-1.5 flex">
        <button
          type="button"
          className="btn btn-ghost btn-icon"
          aria-label={t('Previous month')}
          onClick={() => onTurn(-1)}
        >
          <ChevronLeft size={16} />
        </button>
        <button
          type="button"
          className="btn btn-ghost btn-icon"
          aria-label={t('Next month')}
          disabled={isLast}
          onClick={() => onTurn(1)}
        >
          <ChevronRight size={16} />
        </button>
      </div>
    </div>
  );
}

function DayMark({
  day,
  count,
  isToday,
  isPicked,
  onPick,
}: {
  day: string;
  count: number;
  isToday: boolean;
  isPicked: boolean;
  onPick: () => void;
}) {
  const number = Number(day.slice(8));
  const mark = 'mx-auto grid h-8 w-8 place-items-center rounded-full text-[13px] tabular-nums';
  if (count === 0)
    return (
      <span className={cn(mark, isToday ? 'font-semibold text-tx' : 'text-mu')}>{number}</span>
    );
  return (
    <button
      type="button"
      aria-pressed={isPicked}
      aria-label={`${formatDay(day)}: ${countOfWorkouts(count)}`}
      title={countOfWorkouts(count)}
      className={cn(
        mark,
        'font-semibold',
        isPicked ? 'bg-ac text-on-accent' : 'bg-acl text-acd hover:underline',
      )}
      onClick={onPick}
    >
      {number}
    </button>
  );
}

/**
 * A month with its training days marked, as the app's history has it. A day narrows the list beside
 * it to its workouts, and so does the month; the same again shows all.
 */
export function HistoryCalendar() {
  const today = todayString();
  const { days, show, showAll } = useHistoryDays();
  const [month, setMonth] = useState(() => monthOf(days?.to ?? today));
  const { data } = useStats<ActivityYear>('/v1/stats/activity', { year: month.slice(0, 4) });
  const trained = new Map(data?.days.map(({ day, workout_ids: ids }) => [day, ids.length]));
  const isIn = (day: string) => day.slice(0, 7) === month.slice(0, 7);
  const count = [...trained].reduce((sum, [day, each]) => sum + (isIn(day) ? each : 0), 0);
  const whole = monthSpan(month);
  const pick = (span: DaySpan) => (isSame(days, span) ? showAll() : show(span));
  return (
    <section aria-label={t('Training days')} className="max-w-[340px]">
      <MonthHead
        month={month}
        isLast={month >= monthOf(today)}
        onTurn={(by) => setMonth(shiftMonth(month, by))}
      />
      <div className="grid grid-cols-7 gap-y-1">
        {WEEKDAYS.map((name) => (
          <span key={name} className="pb-1 text-center text-xs text-mu">
            {name}
          </span>
        ))}
        {monthWeeks(month)
          .flat()
          .map((day) =>
            isIn(day) ? (
              <DayMark
                key={day}
                day={day}
                count={trained.get(day) ?? 0}
                isToday={day === today}
                isPicked={isSame(days, { from: day, to: day })}
                onPick={() => pick({ from: day, to: day })}
              />
            ) : (
              <span key={day} />
            ),
          )}
      </div>
      <p className="mt-3 flex flex-wrap items-baseline justify-between gap-x-3 text-[13px]">
        <span className="text-mu">{data ? countOfWorkouts(count) : ''}</span>
        {count > 0 && (
          <button type="button" className="link" onClick={() => pick(whole)}>
            {isSame(days, whole)
              ? t('Show all workouts')
              : t('Show {month} only', { month: monthName.format(dateOf(month)) })}
          </button>
        )}
      </p>
    </section>
  );
}
