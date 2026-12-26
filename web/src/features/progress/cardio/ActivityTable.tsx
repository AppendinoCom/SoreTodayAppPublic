import { activityName } from '../../../cardio/activityName';
import type { CardioModality, CardioOverTime } from '../../../api/types';
import { Change } from '../../../stats/Figures';
import { isComparable } from '../../../stats/period';
import { useUnits } from '../../../stats/useStats';
import {
  distanceText,
  hoursText,
  paceText,
  percentChange,
  shareChange,
  type Units,
} from '../../../stats/words';
import { cn } from '../../../ui/cn';
import { DataTable, type Column } from '../../../ui/DataTable';
import { Section } from '../../../ui/Section';
import { useSorting } from '../../../ui/sorting';
import { t } from '../../../text/text';
import { countOfSessions } from '../../../text/counts';

const shownName = ({ modality, name }: CardioModality) => activityName({ id: modality, name });

const none = <span className="text-mu">–</span>;

/** Time over distance of the whole period, for activities that have both. */
const averagePace = ({ seconds, meters, pace_style }: CardioModality) =>
  meters > 0 && pace_style !== 'none' ? seconds / (meters / 1000) : null;

/** The time of the period before; a percentage only against a whole one. */
function beforeColumns(data: CardioOverTime): Column<CardioModality>[] {
  if (data.before === null) return [];
  const compares = isComparable(data.period);
  return [
    {
      key: 'before',
      header: t('Time before'),
      numeric: true,
      cell: ({ seconds, before }) => {
        const was = before?.seconds ?? 0;
        const change = compares ? shareChange(seconds, was) : null;
        return (
          <Change>
            {change === null ? hoursText(was) : `${percentChange(change)} · ${hoursText(was)}`}
          </Change>
        );
      },
    },
  ];
}

function columnsOf(data: CardioOverTime, units: Units): Column<CardioModality>[] {
  return [
    {
      key: 'name',
      header: t('Activity'),
      className: 'font-medium',
      sortBy: (activity) => shownName(activity),
      cell: (activity) => shownName(activity),
    },
    {
      key: 'sessions',
      header: t('Sessions'),
      numeric: true,
      sortBy: (activity) => activity.sessions,
      cell: (activity) => activity.sessions,
    },
    {
      key: 'time',
      header: t('Time'),
      numeric: true,
      sortBy: (activity) => activity.seconds,
      cell: (activity) => hoursText(activity.seconds),
    },
    {
      key: 'share',
      header: t('Of all time'),
      numeric: true,
      className: 'text-mu',
      sortBy: (activity) => activity.seconds,
      cell: (activity) => `${Math.round((activity.seconds / (data.now.seconds || 1)) * 100)}%`,
    },
    {
      key: 'distance',
      header: t('Distance'),
      numeric: true,
      sortBy: (activity) => activity.meters,
      cell: (activity) =>
        activity.meters > 0 ? distanceText(activity.meters, units.distance, 1) : none,
    },
    {
      key: 'pace',
      header: t('Average'),
      numeric: true,
      cell: (activity) => {
        const pace = averagePace(activity);
        return pace === null ? none : paceText(pace, units.distance, activity.pace_style);
      },
    },
    {
      key: 'heart',
      header: t('Heart rate'),
      numeric: true,
      sortBy: (activity) => activity.heart_rate,
      cell: (activity) =>
        activity.heart_rate === null
          ? none
          : t('{heartRate} bpm', { heartRate: activity.heart_rate }),
    },
  ];
}

interface ActivityTableProps {
  data: CardioOverTime;
  picked: CardioModality | null;
  /** Without it there is nothing to pick between. */
  onPick: ((activity: CardioModality) => void) | undefined;
}

/** The activities of the period side by side; one picked is all the page then shows. */
export function ActivityTable({ data, picked, onPick }: ActivityTableProps) {
  const units = useUnits();
  const columns = [...columnsOf(data, units), ...beforeColumns(data)];
  const { rows, sort } = useSorting(data.modalities, columns, { key: 'time', isDescending: true });
  return (
    <Section title={t('By activity')}>
      <DataTable
        label={t('Activities')}
        columns={columns}
        rows={rows}
        rowKey={(activity) => activity.modality}
        sort={sort}
        selectedKey={picked?.modality}
        {...(onPick ? { onRowSelect: onPick } : {})}
      />
      <ul className="lg:hidden">
        {rows.map((activity) => (
          <li key={activity.modality} className="border-b border-line">
            {onPick ? (
              <button
                type="button"
                aria-pressed={activity === picked}
                className={cn(
                  'block w-full py-2.5 text-left hover:bg-hover',
                  activity === picked && 'bg-acl hover:bg-acl',
                )}
                onClick={() => onPick(activity)}
              >
                <ActivityLine activity={activity} units={units} />
              </button>
            ) : (
              <span className="block py-2.5">
                <ActivityLine activity={activity} units={units} />
              </span>
            )}
          </li>
        ))}
      </ul>
    </Section>
  );
}

/** An activity below `lg`. */
function ActivityLine({ activity, units }: { activity: CardioModality; units: Units }) {
  const pace = averagePace(activity);
  return (
    <span className="block text-sm">
      <span className="flex justify-between gap-3">
        <span className="truncate font-medium">{shownName(activity)}</span>
        <span className="shrink-0 tabular-nums">{hoursText(activity.seconds)}</span>
      </span>
      <span className="block text-xs tabular-nums text-mu">
        {[
          countOfSessions(activity.sessions),
          activity.meters > 0 && distanceText(activity.meters, units.distance, 1),
          pace !== null && paceText(pace, units.distance, activity.pace_style),
          activity.heart_rate !== null && t('{heartRate} bpm', { heartRate: activity.heart_rate }),
        ]
          .filter(Boolean)
          .join(' · ')}
      </span>
    </span>
  );
}
