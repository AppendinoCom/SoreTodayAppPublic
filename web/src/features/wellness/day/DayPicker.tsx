import { ChevronLeft, ChevronRight } from 'lucide-react';
import type { WellnessDay } from '../../../api/types';
import { addDays } from '../../../lib/format';
import { DayStrip } from '../../../wellness/DayStrip';
import { STRIP_DAYS, stripEnd } from '../../../wellness/useShownDay';
import { t } from '../../../text/text';

const FIRST_DAY = '2000-01-01';

/** Two weeks of days with their dots, the way to earlier ones and a day picked from the calendar. */
export function DayPicker({
  days,
  selected,
  today,
  onSelect,
}: {
  days: WellnessDay[];
  selected: string;
  today: string;
  onSelect: (day: string) => void;
}) {
  const end = stripEnd(selected, today);
  const later = addDays(selected, STRIP_DAYS);
  return (
    <div className="flex flex-wrap items-center gap-x-3 gap-y-2 lg:border-b lg:border-line lg:pb-2">
      <button
        type="button"
        className="btn btn-icon btn-ghost"
        aria-label={t('Earlier days')}
        onClick={() => onSelect(addDays(selected, -STRIP_DAYS))}
      >
        <ChevronLeft size={18} />
      </button>
      <DayStrip
        days={days}
        end={end}
        selected={selected}
        onSelect={onSelect}
        length={STRIP_DAYS}
        className="order-first w-full lg:order-none lg:w-auto lg:flex-1"
      />
      <button
        type="button"
        className="btn btn-icon btn-ghost"
        aria-label={t('Later days')}
        disabled={end === today}
        onClick={() => onSelect(later > today ? today : later)}
      >
        <ChevronRight size={18} />
      </button>
      <input
        type="date"
        className="field ml-auto w-auto"
        aria-label={t('Go to a day')}
        value={selected}
        max={today}
        onChange={(event) => {
          const { value } = event.target;
          // While a year is typed the field holds days like 0002-12-14.
          if (value >= FIRST_DAY && value <= today) onSelect(value);
        }}
      />
    </div>
  );
}
