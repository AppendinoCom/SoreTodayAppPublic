import { ArrowLeft } from 'lucide-react';
import { Link, useParams } from 'react-router-dom';
import type { Workout } from '../../api/types';
import { useActivityFor } from '../../cardio/useActivityFor';
import { useExerciseCatalog } from '../../catalog/useExerciseCatalog';
import { useClientPlace } from '../../coaching/clientPlace';
import { useWorkoutTitles } from '../../history/useWorkoutTitles';
import { formatDateTime } from '../../lib/format';
import { unfinishedLabel } from '../../lib/workoutStatus';
import { EffortFor } from '../../prefs/EffortShown';
import { PageColumns } from '../../ui/PageColumns';
import { ErrorState, PageHeader, PageLoader, SectionCard } from '../../ui/States';
import { Status } from '../../ui/Status';
import { MuscleSets, NewBests } from './summary/SummarySections';
import { useWorkoutDetail, useWorkoutSummary } from './useWorkoutDetail';
import { WorkoutExerciseList } from './WorkoutExercises';
import { useWorkoutEffort } from './workoutPlan';
import { WorkoutStats } from './WorkoutStats';
import { t } from '../../text/text';

function ReadHeader({ workout }: { workout: Workout }) {
  const place = useClientPlace();
  const titles = useWorkoutTitles([workout]);
  const program = [titles.position(workout), titles.programName(workout.program_id)];
  const state = unfinishedLabel(workout);
  return (
    <PageHeader
      back={
        place && (
          <Link to={place.path} className="link inline-flex items-center gap-1 text-sm">
            <ArrowLeft size={14} aria-hidden /> {place.label}
          </Link>
        )
      }
      eyebrow={program.filter(Boolean).join(' · ') || undefined}
      title={titles.title(workout)}
      subtitle={formatDateTime(workout.started_at)}
      desktopMeta={[formatDateTime(workout.started_at), ...program].filter(Boolean).join(' · ')}
      actions={state && <Status tone="warn">{state}</Status>}
    />
  );
}

function ReadWorkout({ workout }: { workout: Workout }) {
  const catalog = useExerciseCatalog();
  const activityFor = useActivityFor(catalog);
  const summary = useWorkoutSummary(workout).data;
  const { effort } = useWorkoutEffort(workout, null);
  return (
    <EffortFor own={effort === null ? 'off' : 'on'}>
      <ReadHeader workout={workout} />
      <PageColumns
        main={
          <>
            <WorkoutStats {...{ workout, activityFor, summary }} />
            <WorkoutExerciseList
              {...{ workout, activityFor }}
              nameOf={catalog.nameOf}
              edits={null}
              notes={summary?.notes ?? []}
              records={summary?.records ?? []}
            />
          </>
        }
        aside={
          <>
            {workout.note && (
              <SectionCard title={t('Note')}>
                <p className="whitespace-pre-line break-words text-sm">{workout.note}</p>
              </SectionCard>
            )}
            {summary && (
              <>
                <NewBests records={summary.records} />
                <MuscleSets muscles={summary.muscles} />
              </>
            )}
          </>
        }
      />
    </EffortFor>
  );
}

/** A workout of one of the coach's clients, only to read; it is changed in Manage client. */
export function ClientWorkoutPage() {
  const { id = '' } = useParams();
  const { query } = useWorkoutDetail(id);
  if (query.isPending) return <PageLoader label={t('Loading workout…')} />;
  if (query.isError) return <ErrorState error={query.error} onRetry={() => void query.refetch()} />;
  return <ReadWorkout workout={query.data} />;
}
