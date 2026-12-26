import { ChevronLeft, ChevronRight, MessageSquareText } from 'lucide-react';
import { useState } from 'react';
import { useSearchParams } from 'react-router-dom';
import { useClientCalendar } from '../../../coaching/useCoachOverview';
import { todayString } from '../../../lib/format';
import { monthOf, monthWeeks, shiftMonth } from '../../../lib/monthGrid';
import { cn } from '../../../ui/cn';
import { ErrorState, SectionCard, Spinner } from '../../../ui/States';
import { itemsOf, plannedState, type CalendarDayItems } from './calendarDay';
import { DayNotesDialog } from './DayNotesDialog';
import { usePlannedTitle } from './usePlannedTitle';
import { routineText } from '../../../text/planTexts';
import { inSentence, locale, t } from '../../../text/text';

const WEEKDAYS = [t('Mon'), t('Tue'), t('Wed'), t('Thu'), t('Fri'), t('Sat'), t('Sun')];
const monthLabel = new Intl.DateTimeFormat(locale(), { month: 'long', year: 'numeric' });

function DayCell({
  day,
  inMonth,
  isToday,
  items,
  onOpen,
}: {
  day: string;
  inMonth: boolean;
  isToday: boolean;
  items: CalendarDayItems;
  onOpen: () => void;
}) {
  const titleOf = usePlannedTitle();
  const done = items.workouts.filter((w) => w.finished);
  const summary = [
    ...done.map((w) => t('{title} done', { title: routineText(w.title) })),
    ...items.planned.map((p) => `${titleOf(p)} ${inSentence(plannedState(p) ?? t('Planned'))}`),
    ...(items.notes.length > 0
      ? [
          t('{count, plural, one{{count} note} other{{count} notes}}', {
            count: items.notes.length,
          }),
        ]
      : []),
  ].join(', ');
  return (
    <button
      type="button"
      onClick={onOpen}
      aria-label={`${day}${summary ? `: ${summary}` : ''}`}
      className={cn(
        'flex min-h-16 min-w-0 flex-col items-stretch gap-1 border-t border-line py-1.5 pr-1.5 text-left hover:bg-hover sm:min-h-24',
        !inMonth && 'opacity-45',
      )}
    >
      <span className={cn('text-xs tabular-nums', isToday ? 'font-semibold text-acd' : 'text-mu')}>
        {Number(day.slice(8))}
      </span>
      {done.map((w) => (
        <span key={w.id} className="flex min-w-0 items-center gap-1 text-[11.5px]">
          <span className="h-1.5 w-1.5 shrink-0 rounded-full bg-gr" aria-hidden />
          <span className="truncate">{routineText(w.title)}</span>
        </span>
      ))}
      {items.planned.map((p) => (
        <span key={p.id} className="truncate text-[11.5px] text-mu max-sm:hidden">
          {titleOf(p)}
        </span>
      ))}
      {items.notes.length > 0 && <MessageSquareText size={13} className="text-acd" aria-hidden />}
    </button>
  );
}

function MonthNav({
  busy,
  onShift,
  onToday,
}: {
  busy: boolean;
  onShift: (delta: number) => void;
  onToday: () => void;
}) {
  return (
    <div className="flex items-center gap-1">
      {busy && <Spinner className="mr-1 h-4 w-4" />}
      <button
        type="button"
        className="btn btn-ghost btn-icon"
        aria-label={t('Previous month')}
        onClick={() => onShift(-1)}
      >
        <ChevronLeft size={16} />
      </button>
      <button type="button" className="btn btn-secondary btn-sm" onClick={onToday}>
        {t('Today')}
      </button>
      <button
        type="button"
        className="btn btn-ghost btn-icon"
        aria-label={t('Next month')}
        onClick={() => onShift(1)}
      >
        <ChevronRight size={16} />
      </button>
    </div>
  );
}

const DAY = /^\d{4}-\d{2}-\d{2}$/;

/** The day that is open, kept in the address: planning and reading a workout lead back to it. */
function useOpenDay() {
  const [params, setParams] = useSearchParams();
  const asked = params.get('day') ?? '';
  const open = (day: string | null) =>
    setParams(
      (old) => {
        const next = new URLSearchParams(old);
        if (day === null) next.delete('day');
        else next.set('day', day);
        return next;
      },
      { replace: true },
    );
  return [DAY.test(asked) ? asked : null, open] as const;
}

/** A month of the client: workouts done, sessions planned, and the coach's notes; a day opens. */
export function ClientCalendar({ clientId }: { clientId: string }) {
  const today = todayString();
  const [openDay, setOpenDay] = useOpenDay();
  const [month, setMonth] = useState(() => monthOf(openDay ?? today));
  const weeks = monthWeeks(month);
  const from = weeks[0]?.[0] ?? month;
  const to = weeks.at(-1)?.at(-1) ?? month;
  const calendar = useClientCalendar(clientId, from, to);
  const nav = (
    <MonthNav
      busy={calendar.isFetching}
      onShift={(delta) => setMonth((m) => shiftMonth(m, delta))}
      onToday={() => setMonth(monthOf(today))}
    />
  );
  return (
    <SectionCard title={monthLabel.format(new Date(`${month}T12:00:00`))} actions={nav}>
      {calendar.isError ? (
        <ErrorState error={calendar.error} onRetry={() => void calendar.refetch()} />
      ) : (
        <div className="grid grid-cols-7 [&>*]:min-w-0">
          {WEEKDAYS.map((name) => (
            <span key={name} className="eyebrow pb-1">
              {name}
            </span>
          ))}
          {weeks.flat().map((day) => (
            <DayCell
              key={day}
              day={day}
              inMonth={day.slice(0, 7) === month.slice(0, 7)}
              isToday={day === today}
              items={itemsOf(calendar.data, day)}
              onOpen={() => setOpenDay(day)}
            />
          ))}
        </div>
      )}
      <DayNotesDialog
        clientId={clientId}
        day={openDay}
        items={openDay === null ? null : itemsOf(calendar.data, openDay)}
        onClose={() => setOpenDay(null)}
      />
    </SectionCard>
  );
}
