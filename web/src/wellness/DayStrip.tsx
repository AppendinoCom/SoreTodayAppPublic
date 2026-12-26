import { useEffect, useRef } from 'react';
import type { WellnessDay } from '../api/types';
import { formatDay, parseDay, todayString } from '../lib/format';
import { cn } from '../ui/cn';
import { DIAL_TONES } from '../ui/Dials';
import { bandTone, hasData } from './snapshot';
import { dayRange } from './wellnessMath';
import { locale } from '../text/text';

const letter = new Intl.DateTimeFormat(locale(), { weekday: 'narrow' });

/** The day's Readiness as a dot in its colour; a quiet one for a day with other data. */
export function dotColor(day: WellnessDay): string {
  if (day.scores?.readiness != null) return DIAL_TONES[bandTone(day.scores.readinessBand)].stroke;
  return hasData(day) ? 'var(--mu)' : 'transparent';
}

/** The days up to `end` with a dot each, like the strip over the app's Wellness tab. */
export function DayStrip({
  days,
  end = todayString(),
  selected,
  onSelect,
  length = 7,
  className,
}: {
  days: WellnessDay[];
  end?: string;
  selected: string;
  onSelect: (day: string) => void;
  length?: number;
  className?: string;
}) {
  const strip = useRef<HTMLDivElement>(null);
  // Too narrow for every day, the strip scrolls; the picked day is never the one out of sight.
  useEffect(() => {
    const box = strip.current;
    const picked = box?.querySelector<HTMLElement>('[aria-pressed="true"]');
    if (box && picked) {
      box.scrollLeft =
        picked.offsetLeft - box.offsetLeft - (box.clientWidth - picked.offsetWidth) / 2;
    }
  }, [selected, end]);
  return (
    <div ref={strip} className={cn('scrollbar-thin flex min-w-0 gap-1 overflow-x-auto', className)}>
      {dayRange(days, length, end).map((day) => {
        const date = parseDay(day.day);
        const isActive = day.day === selected;
        return (
          <button
            key={day.day}
            type="button"
            className={cn(
              'flex flex-1 flex-col items-center gap-1 rounded-2xl px-1 py-2 lg:rounded-none lg:border-b-2',
              length > 7 && 'min-w-[2.6rem] lg:min-w-[1.9rem]',
              isActive
                ? 'bg-acl text-acd lg:border-tx lg:bg-transparent lg:text-tx'
                : 'text-tx hover:bg-seg lg:border-transparent lg:hover:bg-hover',
            )}
            aria-pressed={isActive}
            aria-label={formatDay(day.day)}
            onClick={() => onSelect(day.day)}
          >
            <span className={cn('text-secondary', isActive ? 'text-acd lg:text-tx' : 'text-mu')}>
              {letter.format(date)}
            </span>
            <span className="text-section tabular-nums lg:text-[15px] lg:font-medium">
              {date.getDate()}
            </span>
            <span className="h-1.5 w-1.5 rounded-full" style={{ background: dotColor(day) }} />
          </button>
        );
      })}
    </div>
  );
}
