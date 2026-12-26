import { useQuery } from '@tanstack/react-query';
import type { WellnessDay, WorkoutPage } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { useLogPastDialog } from '../../history/LogPastWorkout';
import { formatNumber, todayString } from '../../lib/format';
import { Figures, type Figure } from '../../stats/Figures';
import { SectionCard } from '../../ui/States';
import { dayDone } from './dayDone';
import { DoneList, RecordsToday } from './DoneToday';
import { useDoneContext } from './useDoneContext';
import { t } from '../../text/text';

/** What the phone counted of the day, and the day's Strain once something was trained. */
function figuresOf(day: WellnessDay | undefined, hasTrained: boolean): Figure[] {
  const { steps, activeEnergy } = day?.values ?? {};
  const strain = day?.scores?.strain;
  const points = Math.round(strain ? strain.lifting + strain.cardio : 0);
  return [
    ...(steps == null ? [] : [{ key: 'steps', label: t('Steps'), value: formatNumber(steps, 0) }]),
    ...(activeEnergy == null
      ? []
      : [
          {
            key: 'energy',
            label: t('Active energy'),
            value: t('{energy} kcal', { energy: formatNumber(activeEnergy, 0) }),
          },
        ]),
    ...(hasTrained && points > 0
      ? [{ key: 'strain', label: t('Strain'), value: formatNumber(points, 0) }]
      : []),
  ];
}

/** The day's movement and its sessions, each opening, and logging one more. */
export function ActivityTodayCard({ day }: { day: WellnessDay | undefined }) {
  const { api } = useAuth();
  const today = todayString();
  const workouts =
    useQuery({
      queryKey: ['workouts', 'recent'],
      queryFn: () => api.get<WorkoutPage>('/v1/workouts', { limit: 14 }),
    }).data?.workouts ?? [];
  const done = dayDone(workouts, today, useDoneContext(workouts));
  const log = useLogPastDialog('activity');
  const figures = figuresOf(day, done !== null);
  return (
    <SectionCard
      title={t('Activity today')}
      actions={
        <button type="button" className="link text-sm" onClick={log.open}>
          {t('Log an activity')}
        </button>
      }
    >
      {figures.length > 0 && <Figures items={figures} />}
      {done && (
        <div className="mt-2">
          <DoneList done={done} />
          <RecordsToday day={today} done={done} />
        </div>
      )}
      {figures.length === 0 && !done && <p className="text-sm text-mu">{t('Nothing yet today')}</p>}
      {log.dialog}
    </SectionCard>
  );
}
