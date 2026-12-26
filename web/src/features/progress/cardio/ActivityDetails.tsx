import { activityName } from '../../../cardio/activityName';
import { ChevronRight } from 'lucide-react';
import { Link } from 'react-router-dom';
import type { CardioModality } from '../../../api/types';
import type { DistanceUnit } from '../../../prefs/appPrefs';
import { formatClock, formatFixed, formatDay, formatMonthDay } from '../../../lib/format';
import { useOpens } from '../../../stats/opens';
import { useUnits } from '../../../stats/useStats';
import { distanceText, paceAxis, paceText } from '../../../stats/words';
import { ChartEmpty } from '../../../ui/charts/ChartParts';
import { clockTicks } from '../../../ui/charts/scale';
import { TrendChart } from '../../../ui/charts/TrendChart';
import { Section } from '../../../ui/Section';
import { dayOf } from '../../../stats/moment';
import { t } from '../../../text/text';

const HALF_MARATHON = 21_097;

const distanceName = (meters: number) =>
  meters === HALF_MARATHON
    ? t('Half marathon')
    : meters < 1000
      ? t('{meters} m', { meters })
      : t('{meters} km', { meters: Math.floor(meters / 1000) });

/** One activity: how its pace went, its best efforts and its longest outings. */
export function ActivityDetails({ activity }: { activity: CardioModality }) {
  const unit = useUnits().distance;
  const bests = bestsOf(activity, unit);
  const hasPace = activity.pace.length > 0;
  if (!hasPace && bests.length === 0) return null;
  return (
    <Section title={activityName({ id: activity.modality, name: activity.name })}>
      <div className="grid gap-x-12 gap-y-6 pt-3 lg:grid-cols-[minmax(0,1fr)_minmax(0,22rem)]">
        <PaceTrend activity={activity} unit={unit} />
        <ul className="lg:-mt-2">
          {bests.map((best) => (
            <li key={best.label} className="border-b border-line">
              <Link
                to={`/progress/history/${best.workoutId}`}
                className="flex items-center gap-3 py-2 text-sm hover:bg-hover"
              >
                <span className="min-w-0 flex-1">
                  {best.label}
                  <span className="block text-xs text-mu">{formatDay(dayOf(best.at))}</span>
                </span>
                <span className="text-right tabular-nums">
                  <span className="font-medium">{best.value}</span>
                  <span className="block text-xs text-mu">{best.detail}</span>
                </span>
                <ChevronRight size={16} className="text-li" aria-hidden />
              </Link>
            </li>
          ))}
        </ul>
      </div>
    </Section>
  );
}

interface Best {
  label: string;
  value: string;
  detail: string;
  at: string;
  workoutId: string;
}

function bestsOf(activity: CardioModality, unit: DistanceUnit): Best[] {
  const pace = (seconds: number, meters: number) =>
    meters > 0 && activity.pace_style !== 'none'
      ? paceText(seconds / (meters / 1000), unit, activity.pace_style)
      : '';
  const { longest, farthest } = activity;
  return [
    ...activity.best.map((effort) => ({
      label: t('Best {distance}', { distance: distanceName(effort.meters) }),
      value: formatClock(effort.seconds),
      detail: pace(effort.seconds, effort.meters),
      at: effort.at,
      workoutId: effort.workout_id,
    })),
    ...(longest
      ? [
          {
            label: t('Longest time'),
            value: formatClock(longest.seconds),
            detail: longest.meters > 0 ? distanceText(longest.meters, unit) : '',
            at: longest.at,
            workoutId: longest.workout_id,
          },
        ]
      : []),
    ...(farthest
      ? [
          {
            label: t('Farthest'),
            value: distanceText(farthest.meters, unit),
            detail: pace(farthest.seconds, farthest.meters),
            at: farthest.at,
            workoutId: farthest.workout_id,
          },
        ]
      : []),
  ];
}

function PaceTrend({ activity, unit }: { activity: CardioModality; unit: DistanceUnit }) {
  const opens = useOpens();
  const { pace, pace_style: style, name } = activity;
  const axis = paceAxis(style, unit);
  if (pace.length < 2)
    return (
      <ChartEmpty>
        {style === 'none'
          ? t('This activity has no pace.')
          : t('The pace trend starts with the second session that has a distance and a time.')}
      </ChartEmpty>
    );
  const values = pace.map((point) => axis.value(point.pace));
  return (
    <div className="min-w-0">
      <p className="mb-1 text-[13px] text-mu">
        {axis.isSpeed ? t('Speed of each session') : t('Pace of each session, lower is faster')}
      </p>
      <TrendChart
        label={
          axis.isSpeed
            ? t('{activity}, speed of each session', { activity: name })
            : t('{activity}, pace of each session', { activity: name })
        }
        points={pace.map((point, index) => ({
          key: point.workout_id,
          time: Date.parse(point.at),
          label: formatMonthDay(dayOf(point.at)),
          title: formatDay(dayOf(point.at)),
          values: [values[index] ?? null],
          opens: opens.workout(point.workout_id),
        }))}
        series={[
          { name: axis.isSpeed ? t('Speed') : t('Pace'), color: 'var(--ac)', shape: 'both' },
        ]}
        format={(value) =>
          axis.isSpeed
            ? `${formatFixed(value, 1)} ${axis.unit}`
            : `${formatClock(value)} ${axis.unit}`
        }
        {...(axis.isSpeed ? {} : { ticks: clockTicks(values), tickFormat: formatClock })}
        unit={axis.unit}
        height={200}
      />
    </div>
  );
}
