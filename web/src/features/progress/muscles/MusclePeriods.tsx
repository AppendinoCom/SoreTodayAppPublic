import { useCallback, useState } from 'react';
import { useSearchParams } from 'react-router-dom';
import type { StatsPeriod } from '../../../api/types';
import { todayString } from '../../../lib/format';
import { periodOptions, periodQuery, type Period } from '../../../stats/period';
import {
  parsePickedDays,
  PICKED_DAYS,
  pickedDaysQuery,
  pickedDaysText,
  type PickedDays,
} from '../../../stats/pickedDays';
import { StatsBar } from '../../../stats/StatsBar';
import { usePeriod } from '../../../stats/useStats';
import { SelectField, TextField } from '../../../ui/Fields';
import { Segmented } from '../../../ui/Segmented';
import { useDesktop } from '../../../ui/useDesktop';
import { t } from '../../../text/text';

/** The period of the muscles in the address: one of all statistics, or the days picked here. */
export function useMusclePeriod() {
  const [params, setParams] = useSearchParams();
  const { period } = usePeriod();
  const days = parsePickedDays(params.get(PICKED_DAYS));
  const setDays = useCallback(
    (next: PickedDays) =>
      setParams(
        (old) => {
          const changed = new URLSearchParams(old);
          changed.delete('in');
          changed.set(PICKED_DAYS, pickedDaysText(next));
          return changed;
        },
        { replace: true },
      ),
    [setParams],
  );
  return { days, setDays, query: days === null ? periodQuery(period) : pickedDaysQuery(days) };
}

type Choice = Period | 'this' | 'last' | 'own';

const optionsOf = (isShort: boolean): { value: Choice; label: string }[] => [
  { value: 'this', label: t('This week') },
  { value: 'last', label: t('Last week') },
  ...periodOptions(isShort),
  { value: 'own', label: t('Days') },
];

/** The first and the last day; what is typed counts once both make a span. */
function OwnDays({
  from,
  to,
  onChange,
}: {
  from: string;
  to: string;
  onChange: (days: PickedDays) => void;
}) {
  const [typed, setTyped] = useState({ from, to });
  const today = todayString();
  const type = (part: Partial<typeof typed>) => {
    const next = { ...typed, ...part };
    setTyped(next);
    const days = parsePickedDays(`${next.from}..${next.to}`);
    if (days !== null && next.to <= today) onChange(days);
  };
  const isWrong = typed.from !== '' && typed.to !== '' && typed.from > typed.to;
  return (
    <div className="-mt-1 mb-6 flex flex-wrap items-end gap-3">
      <TextField
        type="date"
        label={t('First day')}
        max={typed.to || today}
        value={typed.from}
        onChange={(event) => type({ from: event.target.value })}
      />
      <TextField
        type="date"
        label={t('Last day')}
        min={typed.from}
        max={today}
        value={typed.to}
        onChange={(event) => type({ to: event.target.value })}
      />
      {isWrong && (
        <p role="alert" className="text-[13px] text-rd">
          {t('The last day is before the first.')}
        </p>
      )}
    </div>
  );
}

/** The bar of the pages of the muscles: also the running week, the one before and any days. */
export function MuscleStatsBar({
  dates,
  isLoading,
}: {
  dates: StatsPeriod | undefined;
  isLoading: boolean;
}) {
  const { period, setPeriod } = usePeriod();
  const { days, setDays } = useMusclePeriod();
  const isDesktop = useDesktop();
  const isOwn = days !== null && typeof days !== 'string';
  const value: Choice = days === null ? period : isOwn ? 'own' : days;
  const pick = (next: Choice) => {
    if (next === 'this' || next === 'last') return setDays(next);
    if (next !== 'own') return setPeriod(next);
    // They begin as what is on the page.
    if (dates) setDays({ from: dates.from, to: dates.to });
  };
  const options = optionsOf(false);
  const periods = isDesktop ? (
    <Segmented options={options} value={value} onChange={pick} className="-mb-px ml-auto" />
  ) : (
    <SelectField
      label={t('Period')}
      className="w-full max-w-xs"
      value={value}
      options={options}
      onChange={(event) => pick(event.target.value as Choice)}
    />
  );
  return (
    <>
      <StatsBar {...{ dates, isLoading, periods }} />
      {isOwn && <OwnDays {...days} onChange={setDays} />}
    </>
  );
}
