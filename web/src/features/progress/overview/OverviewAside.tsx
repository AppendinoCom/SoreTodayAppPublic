import { ChevronRight } from 'lucide-react';
import type { ReactNode } from 'react';
import { Link } from 'react-router-dom';
import { weekName } from '../../../editor/planUnit';
import { usePlanUnit } from '../../../programs/useProgramDocuments';
import type {
  ActivityYear,
  BodyWeightTrend,
  CardioOverTime,
  RecordEvents,
  TrainingOverTime,
} from '../../../api/types';
import { formatDay, formatFixed, formatMonthDay, parseDay } from '../../../lib/format';
import { formatWeightOf } from '../../../prefs/appPrefs';
import { bucketPoints, useOpens } from '../../../stats/opens';
import { groupRecords } from '../../../stats/recordGroups';
import { usePeriod, useUnits } from '../../../stats/useStats';
import {
  amountChange,
  distanceText,
  hoursText,
  recordLabel,
  recordValue,
} from '../../../stats/words';
import { BarChart } from '../../../ui/charts/BarChart';
import { TrendChart } from '../../../ui/charts/TrendChart';
import { Section } from '../../../ui/Section';
import { shownWeight } from '../../../stats/metrics';
import { t } from '../../../text/text';
import { countOfWeeks } from '../../../text/counts';

function More({ to, children }: { to: string; children: ReactNode }) {
  const { link } = usePeriod();
  return (
    <Link to={link(to)} className="link text-[13px]">
      {children}
    </Link>
  );
}

function Row({ name, value, quiet }: { name: ReactNode; value: ReactNode; quiet?: ReactNode }) {
  return (
    <li className="flex items-baseline justify-between gap-3 border-b border-line py-2 text-sm">
      <span className="min-w-0 truncate">{name}</span>
      <span className="shrink-0 text-right tabular-nums">
        {value}
        {quiet && <span className="ml-2 text-xs text-mu">{quiet}</span>}
      </span>
    </li>
  );
}

/** Weeks in a row, and how much of the running program is done. */
export function ConsistencySection({
  activity,
  run,
}: {
  activity: ActivityYear;
  run: TrainingOverTime['run'];
}) {
  const unit = usePlanUnit(run?.program_id);
  return (
    <Section
      title={t('Consistency')}
      actions={<More to="/progress/activity">{t('Activity')}</More>}
    >
      <ul>
        <Row name={t('Current run')} value={countOfWeeks(activity.current_run)} />
        <Row name={t('Longest run')} value={countOfWeeks(activity.longest_run)} />
        <Row name={t('Workouts in {year}', { year: activity.year })} value={activity.workouts} />
        {run && (
          <Row
            name={run.program_name}
            value={
              run.weeks
                ? t('{week} of {weeks}', { week: weekName(unit, run.week), weeks: run.weeks })
                : weekName(unit, run.week)
            }
            quiet={run.paused ? t('Paused') : undefined}
          />
        )}
      </ul>
    </Section>
  );
}

const LATEST_RECORDS = 5;

export function LatestRecordsSection({ records }: { records: RecordEvents }) {
  const units = useUnits();
  const { link } = usePeriod();
  const latest = groupRecords(records.events).slice(0, LATEST_RECORDS);
  return (
    <Section
      title={t('Latest records')}
      actions={<More to="/progress/records">{t('All records')}</More>}
    >
      {latest.length === 0 ? (
        <p className="py-2.5 text-sm text-mu">{t('No records in this period.')}</p>
      ) : (
        <ul>
          {latest.map((group) => {
            const [event] = group.events;
            if (!event) return null;
            return (
              <li key={group.key} className="border-b border-line">
                <Link
                  to={link(`/progress/exercises/${encodeURIComponent(group.exerciseId)}`)}
                  className="flex items-center gap-3 py-2 text-sm hover:bg-hover"
                >
                  <span className="min-w-0 flex-1">
                    <span className="block truncate">{group.name}</span>
                    <span className="block truncate text-xs text-mu">
                      {formatMonthDay(group.day)} ·{' '}
                      {group.events.length > 1
                        ? t('{record} and {count} more', {
                            record: recordLabel(event.kind),
                            count: group.events.length - 1,
                          })
                        : recordLabel(event.kind)}
                    </span>
                  </span>
                  <span className="shrink-0 font-medium tabular-nums">
                    {recordValue(event.kind, event.value, units)}
                  </span>
                  <ChevronRight size={16} className="shrink-0 text-li" aria-hidden />
                </Link>
              </li>
            );
          })}
        </ul>
      )}
    </Section>
  );
}

export function CardioSection({ cardio }: { cardio: CardioOverTime }) {
  const units = useUnits();
  const opens = useOpens();
  const { now, series, period } = cardio;
  if (now.sessions === 0) return null;
  return (
    <Section
      title={t('Cardio')}
      meta={`${hoursText(now.seconds)}${now.meters > 0 ? ` · ${distanceText(now.meters, units.distance, 1)}` : ''}`}
      actions={<More to="/progress/cardio">{t('All cardio')}</More>}
    >
      <div className="pt-3">
        <BarChart
          label={t('Cardio time')}
          points={bucketPoints(
            series,
            period.to,
            (bucket) => [bucket.seconds / 60],
            (bucket, isMonth) => (bucket.sessions > 0 ? opens.history(bucket, isMonth) : undefined),
          )}
          series={[{ name: t('Time'), color: 'var(--ac)' }]}
          format={(minutes) => hoursText(minutes * 60)}
          unit="min"
          height={120}
        />
      </div>
    </Section>
  );
}

export function WeightSection({
  trend,
  showLink,
}: {
  trend: BodyWeightTrend;
  /** A coach sees the weight of a client but has no page of it. */
  showLink: boolean;
}) {
  const unit = useUnits().weight;
  const opens = useOpens();
  const { latest, points, month_change: month } = trend;
  if (!latest) return null;
  return (
    <Section
      title={t('Body weight')}
      meta={formatWeightOf(latest.kilograms, unit)}
      actions={showLink && <More to="/body">{t('Body')}</More>}
    >
      {points.length > 0 && (
        <div className="pt-3">
          <TrendChart
            label={t('Body weight, average of seven days')}
            points={points.map((point) => ({
              key: point.day,
              time: parseDay(point.day).getTime(),
              label: formatMonthDay(point.day),
              title: formatDay(point.day),
              values: [shownWeight(point.average, unit)],
              opens: showLink ? opens.weighIn(point.day) : undefined,
            }))}
            series={[{ name: t('7-day average'), color: 'var(--ac)', shape: 'line' }]}
            format={(value) => `${formatFixed(value, 1)} ${unit}`}
            unit={unit}
            height={120}
          />
        </div>
      )}
      {month && (
        <p className="pt-1.5 text-xs text-mu">
          {t('{change} in 4 weeks', {
            change: `${amountChange(shownWeight(month.change, unit))} ${unit}`,
          })}
        </p>
      )}
    </Section>
  );
}
