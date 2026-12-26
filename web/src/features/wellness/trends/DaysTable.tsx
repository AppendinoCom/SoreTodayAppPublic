import { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import type { WellnessDay } from '../../../api/types';
import { formatDay, formatNumber } from '../../../lib/format';
import { DataTable, type Column } from '../../../ui/DataTable';
import { Section } from '../../../ui/Section';
import { dotColor } from '../../../wellness/DayStrip';
import { dayPath } from '../../../wellness/trendPoints';
import { sleepMinutesOf } from '../../../wellness/wellnessMath';
import { durationText } from '../../../wellness/words';
import { t } from '../../../text/text';

/** Rows before the rest is asked for. */
const FIRST_ROWS = 14;

const dash = (value: string | null) => value ?? '–';
const whole = (value: number | null | undefined) => (value == null ? null : formatNumber(value, 0));

function asleepText(day: WellnessDay): string | null {
  const minutes = sleepMinutesOf(day) ?? day.scores?.sleepDetails?.asleep ?? null;
  return minutes === null ? null : durationText(minutes);
}

const Dot = ({ day }: { day: WellnessDay }) => (
  <span className="h-2 w-2 shrink-0 rounded-full" style={{ background: dotColor(day) }} />
);

const number = (
  key: string,
  header: string,
  width: string,
  text: (day: WellnessDay) => string | null,
): Column<WellnessDay> => ({ key, header, numeric: true, width, cell: (day) => dash(text(day)) });

const COLUMNS: Column<WellnessDay>[] = [
  {
    key: 'day',
    header: t('Day'),
    cell: (day) => (
      <span className="flex items-center gap-2.5 whitespace-nowrap">
        <Dot day={day} />
        {formatDay(day.day)}
      </span>
    ),
  },
  number('readiness', t('Readiness'), 'w-24', ({ scores }) => whole(scores?.readiness)),
  number('sleep', t('Sleep'), 'w-20', ({ scores }) => whole(scores?.sleep)),
  number('strain', t('Strain'), 'w-20', ({ scores }) => whole(scores?.strain?.value)),
  number('asleep', t('Asleep'), 'w-28', asleepText),
  number('hrv', t('HRV'), 'w-20', ({ values }) => whole(values.hrv)),
  number('nightHr', t('Night HR'), 'w-20', ({ values }) => whole(values.nightHr)),
  number('steps', t('Steps'), 'w-20', ({ values }) => whole(values.steps)),
];

/** What a day's row says on the phone, under its date. */
function rowText({ scores, check_in: answers }: WellnessDay): string {
  const { readiness, sleep, strain } = scores ?? {};
  return [
    readiness == null ? null : t('Readiness {readiness}', { readiness }),
    sleep == null ? null : t('Sleep {sleep}', { sleep }),
    strain?.value ? t('Strain {strain}', { strain: strain.value }) : null,
    answers ? t('Checked in') : null,
  ]
    .filter(Boolean)
    .join(' · ');
}

/** The days of the range, the newest first; each opens on its own. */
export function DaysTable({ days }: { days: readonly WellnessDay[] }) {
  const navigate = useNavigate();
  const [showsAll, setShowsAll] = useState(false);
  const shown = showsAll ? days : days.slice(0, FIRST_ROWS);
  return (
    <Section title={t('Days')}>
      <DataTable
        label={t('Wellness by day')}
        columns={COLUMNS}
        rows={shown}
        rowKey={({ day }) => day}
        onRowSelect={({ day }) => void navigate(dayPath(day))}
      />
      <ul className="lg:hidden">
        {shown.map((day) => (
          <li key={day.day} className="border-b border-line">
            <Link to={dayPath(day.day)} className="flex items-center gap-3 py-2.5 text-sm">
              <Dot day={day} />
              <span className="min-w-0">
                <span className="block font-medium">{formatDay(day.day)}</span>
                <span className="block truncate text-xs text-mu">{rowText(day)}</span>
              </span>
            </Link>
          </li>
        ))}
      </ul>
      {!showsAll && days.length > FIRST_ROWS && (
        <button type="button" className="link py-2.5 text-[13px]" onClick={() => setShowsAll(true)}>
          {t('Show all {count}', { count: days.length })}
        </button>
      )}
    </Section>
  );
}
