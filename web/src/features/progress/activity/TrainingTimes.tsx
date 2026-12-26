import type { TrainingOverTime } from '../../../api/types';
import { hoursText } from '../../../stats/words';
import { addDays, formatShortWeekday } from '../../../lib/format';
import { BarChart } from '../../../ui/charts/BarChart';
import { Section } from '../../../ui/Section';
import { shownHours, WEEKDAYS } from './times';
import { t } from '../../../text/text';
import { countOfWorkouts } from '../../../text/counts';

/** Any Monday: the short names of the days are the language's. */
const A_MONDAY = '2026-12-21';
const SERIES = [{ name: t('Workouts'), color: 'var(--ac)' }];
const workouts = (value: number) => countOfWorkouts(value);

/** On which days and at what hours the workouts of the period began. */
export function TrainingTimes({ training }: { training: TrainingOverTime }) {
  const { weekdays, hours, totals } = training;
  if (totals.workouts === 0) return null;
  const note = ({ sets, seconds }: { sets: number; seconds: number }) =>
    `${t('{count, plural, one{{count} work set} other{{count} work sets}}', { count: Math.round(sets) })}, ${hoursText(seconds)}`;
  return (
    <div className="grid gap-x-12 gap-y-8 lg:grid-cols-2 [&>*]:min-w-0">
      <Section title={t('By weekday')}>
        <div className="pt-3">
          <BarChart
            label={t('Workouts by weekday')}
            points={weekdays.map((entry) => ({
              key: String(entry.weekday),
              label: formatShortWeekday(addDays(A_MONDAY, entry.weekday - 1)),
              title: WEEKDAYS[entry.weekday - 1] ?? '',
              values: [entry.workouts],
              note: note(entry),
            }))}
            series={SERIES}
            format={workouts}
            whole
            isOverTime={false}
            height={180}
          />
        </div>
      </Section>
      <Section title={t('By time of day')} meta={t('The hour a workout began')}>
        <div className="pt-3">
          <BarChart
            label={t('Workouts by hour')}
            points={shownHours(hours).map((entry) => ({
              key: String(entry.hour),
              label: String(entry.hour).padStart(2, '0'),
              title: `${String(entry.hour).padStart(2, '0')}:00 – ${String(entry.hour).padStart(2, '0')}:59`,
              values: [entry.workouts],
              note: note(entry),
            }))}
            series={SERIES}
            format={workouts}
            whole
            isOverTime={false}
            height={180}
          />
        </div>
      </Section>
    </div>
  );
}
