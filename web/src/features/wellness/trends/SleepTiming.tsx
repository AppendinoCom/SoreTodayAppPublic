import { formatDay, formatMonthDay, parseDay } from '../../../lib/format';
import { Section } from '../../../ui/Section';
import { Plot } from '../../../ui/charts/Plot';
import type { Ticks } from '../../../ui/charts/scale';
import type { TipText } from '../../../ui/charts/ChartParts';
import { bankFact } from '../../../wellness/sleepText';
import { clockMinute, dayPath, type NightTiming } from '../../../wellness/trendPoints';
import { clockSpread, mean } from '../../../wellness/trends';
import { clockText, durationText } from '../../../wellness/words';
import { TrendNumber } from './TrendLine';
import { t, tc } from '../../../text/text';

const DAY_MS = 24 * 60 * 60 * 1000;
const COLOR = 'var(--pu)';

/** Whole hours, or every second one, that hold every night; earlier times are higher up. */
export function hourTicks(nights: readonly NightTiming[]): Ticks {
  const first = Math.floor(Math.min(...nights.map(({ bed }) => bed)) / 60);
  const last = Math.ceil(Math.max(...nights.map(({ wake }) => wake)) / 60);
  const step = last - first > 8 ? 3 : 2;
  const values: number[] = [];
  for (let hour = last; hour >= first; hour -= step) values.push(-hour * 60);
  const top = values[values.length - 1] ?? 0;
  if (top < -first * 60) values.push(top + step * 60);
  return { low: -last * 60, high: values[values.length - 1] ?? 0, values };
}

const clockOf = (afterNoon: number) => clockText(clockMinute(afterNoon));

function tipOf({ day, bed, wake, asleep, needed, isLogged }: NightTiming): TipText {
  const row = (name: string, value: string, color = '') => ({ name, value, color });
  return {
    title: formatDay(day),
    rows: [
      row(isLogged ? tc('moment', 'In bed') : tc('moment', 'Asleep'), clockOf(bed), COLOR),
      row(tc('moment', 'Awake'), clockOf(wake), COLOR),
      ...(asleep === null ? [] : [row(t('Slept'), durationText(asleep))]),
      ...(needed === null ? [] : [row(t('Needed'), durationText(needed))]),
    ],
    opens: { to: dayPath(day), text: t('Opens the day') },
  };
}

/** A bar a night from falling asleep down to waking, the newest on the right. */
function TimingChart({
  nights,
  from,
  days,
}: {
  nights: readonly NightTiming[];
  from: string;
  days: number;
}) {
  const start = parseDay(from).getTime();
  const slotOf = (day: string) => Math.round((parseDay(day).getTime() - start) / DAY_MS);
  const positions = nights.map(({ day }) => (slotOf(day) + 0.5) / days);
  return (
    <Plot
      label={t('Bedtime to wake time of each night')}
      positions={positions}
      ticks={hourTicks(nights)}
      tickFormat={(value) => clockOf(-value)}
      xTicks={nights.map(({ day }, index) => ({
        at: positions[index] ?? 0,
        label: formatMonthDay(day),
      }))}
      height={190}
      tipOf={(index) => {
        const night = nights[index];
        return night ? tipOf(night) : { title: '', rows: [] };
      }}
    >
      {({ x, y, width, active }) => {
        const thick = Math.min(12, Math.max(1.5, width / days - 2));
        return nights.map(({ day, bed, wake }, index) => (
          <rect
            key={day}
            x={x(positions[index] ?? 0) - thick / 2}
            y={y(-bed)}
            width={thick}
            height={Math.max(1, y(-wake) - y(-bed))}
            rx={Math.min(4, thick / 2)}
            fill={COLOR}
            opacity={active === null || active === index ? 0.85 : 0.35}
          />
        ));
      }}
    </Plot>
  );
}

const averageOf = (values: readonly (number | null)[]): number | null => {
  const known = values.filter((value) => value !== null);
  return known.length === 0 ? null : mean(known);
};

/** What the nights have in common: how far their ends stray and what the last week left. */
function factsOf(nights: readonly NightTiming[], bank: number | null): string[] {
  const bed = clockSpread(nights.map((night) => clockMinute(night.bed)));
  const wake = clockSpread(nights.map((night) => clockMinute(night.wake)));
  return [
    ...(bed === null ? [] : [t('Bedtime ±{minutes} min', { minutes: bed })]),
    ...(wake === null ? [] : [t('Wake ±{minutes} min', { minutes: wake })]),
    ...(bank === null ? [] : [bankFact(bank)]),
  ];
}

/** When the lifter slept: the average night against what was needed, and each of them. */
export function SleepTiming({
  nights,
  from,
  days,
  bank,
  none,
}: {
  nights: readonly NightTiming[];
  from: string;
  days: number;
  bank: number | null;
  /** What to say without a night. */
  none: string;
}) {
  const asleep = averageOf(nights.map((night) => night.asleep));
  const needed = averageOf(nights.map((night) => night.needed));
  return (
    <Section title={t('Sleep timing')} meta={t('Bedtime to wake time')}>
      {asleep === null || nights.length === 0 ? (
        <p className="py-2.5 text-sm text-mu">{none}</p>
      ) : (
        <>
          <TrendNumber value={durationText(asleep)}>
            {t('asleep on average')}
            {needed !== null && ` · ${t('{duration} needed', { duration: durationText(needed) })}`}
          </TrendNumber>
          <TimingChart nights={nights} from={from} days={days} />
        </>
      )}
      <p className="flex flex-wrap gap-x-4 pt-2 text-[13px] text-mu">
        {factsOf(nights, bank).map((fact) => (
          <span key={fact}>{fact}</span>
        ))}
      </p>
    </Section>
  );
}
