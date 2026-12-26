import { activityName } from '../../cardio/activityName';
import { Footprints } from 'lucide-react';
import { Link, useSearchParams } from 'react-router-dom';
import type { CardioModality, CardioOverTime } from '../../api/types';
import { LOG_PAST_PATH } from '../../history/LogPastWorkout';
import { useBackToProgress } from '../../stats/BackToProgress';
import { Figures, type Figure } from '../../stats/Figures';
import { isComparable, periodQuery } from '../../stats/period';
import { StatsBar } from '../../stats/StatsBar';
import { usePeriod, useStats, useUnits } from '../../stats/useStats';
import { distanceText, hoursText, percentChange, shareChange, type Units } from '../../stats/words';
import { EmptyState, ErrorState, PageHeader, PageLoader } from '../../ui/States';
import { ActivityDetails } from './cardio/ActivityDetails';
import { ActivityTable } from './cardio/ActivityTable';
import { activityColors } from './cardio/cardioSeries';
import { CardioWeeks, ZoneWeeks } from './cardio/CardioWeeks';
import { onlyActivity, pickedActivity } from './cardio/oneActivity';
import { t } from '../../text/text';

/** Cardio over a period: time, distance and zones per week, and each activity on its own. */
export function CardioPage() {
  const { period } = usePeriod();
  const query = useStats<CardioOverTime>('/v1/stats/cardio', periodQuery(period));
  return (
    <>
      <PageHeader title={t('Cardio')} back={useBackToProgress()} />
      <StatsBar dates={query.data?.period} isLoading={query.isPlaceholderData} />
      {query.isPending ? (
        <PageLoader label={t('Loading cardio…')} />
      ) : query.isError ? (
        <ErrorState error={query.error} onRetry={() => void query.refetch()} />
      ) : query.data.now.sessions === 0 ? (
        <EmptyState
          icon={<Footprints />}
          title={t('No cardio in this period')}
          body={t('Runs, rides and other cardio show here, from the phone or logged afterwards.')}
          action={
            <Link to={LOG_PAST_PATH} className="btn btn-secondary">
              {t('Log a past workout')}
            </Link>
          }
        />
      ) : (
        <Cardio data={query.data} />
      )}
    </>
  );
}

function figuresOf({ now, before, period, on_target }: CardioOverTime, units: Units): Figure[] {
  const against = (value: number, was: number | undefined, text: (value: number) => string) => {
    if (was === undefined) return undefined;
    const change = isComparable(period) ? shareChange(value, was) : null;
    return change === null
      ? t('before {before}', { before: text(was) })
      : t('{change} · before {before}', { change: percentChange(change), before: text(was) });
  };
  const distance = (meters: number) => distanceText(meters, units.distance, 1);
  return [
    {
      key: 'time',
      label: t('Time'),
      value: hoursText(now.seconds),
      detail: against(now.seconds, before?.seconds, hoursText),
    },
    {
      key: 'distance',
      label: t('Distance'),
      value: distance(now.meters),
      detail: against(now.meters, before?.meters, distance),
    },
    {
      key: 'sessions',
      label: t('Sessions'),
      value: now.sessions,
      detail: against(now.sessions, before?.sessions, String),
    },
    ...(on_target === null
      ? []
      : [
          {
            key: 'target',
            label: t('In the planned zone'),
            value: `${Math.round(on_target * 100)}%`,
            detail: t('of the time with a heart rate'),
          },
        ]),
  ];
}

/** The activity in the address, so that a link shows the same page. */
function useActivity(data: CardioOverTime) {
  const [params, setParams] = useSearchParams();
  const asked = params.get('activity');
  const picked = pickedActivity(data, asked);
  const pick = (activity: CardioModality | null) =>
    setParams(
      (old) => {
        const changed = new URLSearchParams(old);
        if (activity === null || activity === picked) changed.delete('activity');
        else changed.set('activity', activity.modality);
        return changed;
      },
      { replace: true },
    );
  return { picked, pick, isMissing: asked !== null && picked === null };
}

/** What the figures add up. Always there, so that picking a row does not move the table. */
function Scope({
  picked,
  isMissing,
  onClear,
}: {
  picked: CardioModality | null;
  isMissing: boolean;
  onClear: () => void;
}) {
  return (
    <p className="mb-4 flex flex-wrap items-baseline gap-x-3 text-sm">
      <span className="font-medium">
        {picked ? activityName({ id: picked.modality, name: picked.name }) : t('All activities')}
      </span>
      {picked && (
        <button type="button" className="link" onClick={onClear}>
          {t('Show all activities')}
        </button>
      )}
      {isMissing && (
        <span className="text-mu">
          {t('The activity of this link was not done in this period.')}
        </span>
      )}
    </p>
  );
}

function Cardio({ data }: { data: CardioOverTime }) {
  const units = useUnits();
  const { picked, pick, isMissing } = useActivity(data);
  const shown = picked ? onlyActivity(data, picked) : data;
  const hasChoice = data.modalities.length > 1;
  return (
    <div className="space-y-8 lg:space-y-10">
      <div>
        {(hasChoice || isMissing) && (
          <Scope picked={picked} isMissing={isMissing} onClear={() => pick(null)} />
        )}
        <Figures items={figuresOf(shown, units)} />
      </div>
      <ActivityTable data={data} picked={picked} onPick={hasChoice ? pick : undefined} />
      <CardioWeeks data={shown} colors={activityColors(data.modalities)} />
      <ZoneWeeks data={shown} />
      {shown.modalities.map((activity) => (
        <ActivityDetails key={activity.modality} activity={activity} />
      ))}
    </div>
  );
}
