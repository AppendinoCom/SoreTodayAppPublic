import { useQuery } from '@tanstack/react-query';
import { Link } from 'react-router-dom';
import type { StrainDetails, WellnessDay, Workout, WorkoutPage } from '../../../api/types';
import { useAuth } from '../../../auth/AuthProvider';
import { useExerciseCatalog } from '../../../catalog/useExerciseCatalog';
import { useWorkoutTitles } from '../../../history/useWorkoutTitles';
import { formatTime, todayString } from '../../../lib/format';
import { cn } from '../../../ui/cn';
import { Section } from '../../../ui/Section';
import {
  planLine,
  scaleLine,
  sessionRows,
  targetLine,
  uncounted,
  type SessionRow,
} from '../../../wellness/strainText';
import { WhatIsThis } from '../../../wellness/WhatIsThis';
import { pointsText } from '../../../wellness/words';
import { t } from '../../../text/text';

/** The workouts that began on the day, for the names and times behind the load points. */
function useWorkoutsOf(day: string) {
  const { api } = useAuth();
  return useQuery({
    queryKey: ['workouts', 'of-day', day],
    queryFn: () => api.get<WorkoutPage>('/v1/workouts', { from: day, to: day, limit: 20 }),
    staleTime: 30_000,
  });
}

function Title({ workout, children }: { workout: Workout | undefined; children: string }) {
  if (!workout) return <span className="font-medium">{children}</span>;
  return (
    <>
      <Link
        to={`/progress/history/${encodeURIComponent(workout.id)}`}
        className="font-medium hover:underline"
      >
        {children}
      </Link>
      <span className="ml-2 text-xs tabular-nums text-mu">{formatTime(workout.started_at)}</span>
    </>
  );
}

function SessionLine({ row }: { row: SessionRow }) {
  return (
    <li className="flex items-baseline gap-4 border-b border-line py-2 text-sm">
      <span className="min-w-0 flex-1">
        <Title workout={row.workout}>{row.title}</Title>
        <span className="block text-[13px] text-mu">{row.detail}</span>
      </span>
      <span className="font-semibold tabular-nums">{Math.round(row.points)}</span>
    </li>
  );
}

/** The sessions behind the day's Strain, and those the phone has not counted yet. */
function Sessions({ strain, day }: { strain: StrainDetails; day: string }) {
  const isToday = day === todayString();
  const workouts = useWorkoutsOf(day).data?.workouts ?? [];
  const { title } = useWorkoutTitles(workouts);
  const { nameOf } = useExerciseCatalog();
  const rows = sessionRows(strain, workouts, { workout: title, exercise: nameOf });
  const waiting = uncounted(strain, workouts);
  if (rows.length === 0 && waiting.length === 0) {
    return (
      <p className="border-t border-line py-2.5 text-sm text-mu">
        {isToday ? t('Nothing yet today') : t('No training this day')}
      </p>
    );
  }
  return (
    <ul className="border-t border-line">
      {rows.map((row) => (
        <SessionLine key={row.key} row={row} />
      ))}
      {waiting.map((workout) => (
        <li key={workout.id} className="border-b border-line py-2 text-sm">
          <Title workout={workout}>{title(workout)}</Title>
          <span className="block text-[13px] text-mu">
            {t('Not in these numbers yet. Your phone counts it the next time you open the app.')}
          </span>
        </li>
      ))}
      {rows.length > 0 && (
        <li className="flex items-baseline justify-between gap-4 py-2 text-sm">
          <span className="text-mu">{t('Load points')}</span>
          <span className="font-semibold tabular-nums">
            = {Math.round(rows.reduce((sum, row) => sum + row.points, 0))}
          </span>
        </li>
      )}
    </ul>
  );
}

/** The day's Strain: how it was reached, the range Readiness sets and what its scale is. */
export function StrainSection({ day }: { day: WellnessDay }) {
  const strain = day.scores?.strain;
  if (!strain) return null;
  const target = targetLine(strain, day.day === todayString());
  const plan = planLine(strain);
  return (
    <Section title={t('Strain')} meta={pointsText(strain.lifting + strain.cardio)}>
      <div className="space-y-1 py-2.5 text-sm">
        {(target || plan) && (
          <p className="flex flex-wrap gap-x-4">
            {target && <span>{target}</span>}
            {plan && <span className={cn(plan.isAbove ? 'text-am' : 'text-mu')}>{plan.text}</span>}
          </p>
        )}
        <p className="text-[13px] text-mu">{scaleLine(strain)}</p>
      </div>
      <Sessions strain={strain} day={day.day} />
      <WhatIsThis of="strain" />
    </Section>
  );
}
