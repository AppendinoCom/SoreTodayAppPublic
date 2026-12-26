import { Link } from 'react-router-dom';
import { clientWorkoutPath } from '../../../coaching/clientPlace';
import { useClientCalendar } from '../../../coaching/useCoachOverview';
import { addDays, formatDay, todayString } from '../../../lib/format';
import { SectionCard, Spinner } from '../../../ui/States';
import { routineText } from '../../../text/planTexts';
import { t } from '../../../text/text';

/** The client's last workouts of the past five weeks, newest first. */
export function RecentWorkoutsCard({ clientId }: { clientId: string }) {
  const today = todayString();
  const calendar = useClientCalendar(clientId, addDays(today, -34), today);
  const workouts = [...(calendar.data?.workouts ?? [])].reverse().slice(0, 8);
  return (
    <SectionCard title={t('Recent workouts')}>
      {calendar.isPending ? (
        <Spinner />
      ) : workouts.length === 0 ? (
        <p className="text-sm text-mu">{t('No workouts in the last five weeks.')}</p>
      ) : (
        <ul className="divide-y divide-divider">
          {workouts.map((w) => (
            <li key={w.id}>
              <Link
                to={clientWorkoutPath(clientId, w.id)}
                className="group flex items-baseline justify-between gap-3 py-2 text-sm"
              >
                <span className="truncate group-hover:underline">{routineText(w.title)}</span>
                <span className="shrink-0 text-xs text-mu">
                  {formatDay(w.day)}
                  {!w.finished && ` · ${t('not finished')}`}
                </span>
              </Link>
            </li>
          ))}
        </ul>
      )}
    </SectionCard>
  );
}
