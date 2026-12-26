import { muscleWord } from '../../catalog/shownWords';
import { ArrowLeft, Dumbbell } from 'lucide-react';
import type { ReactNode } from 'react';
import { Link, useParams } from 'react-router-dom';
import type { CatalogExercise, ExerciseProgress } from '../../api/types';
import { UNKNOWN_EXERCISE } from '../../catalog/exerciseName';
import { useExerciseCatalog } from '../../catalog/useExerciseCatalog';
import { periodQuery } from '../../stats/period';
import { StatsBar } from '../../stats/StatsBar';
import { usePeriod, useStats } from '../../stats/useStats';
import { useTwoColumns } from '../../ui/useDesktop';
import { PageColumns } from '../../ui/PageColumns';
import { EmptyState, ErrorState, PageHeader, PageLoader } from '../../ui/States';
import { AboutExercise } from './detail/AboutExercise';
import { AllRecords } from './detail/AllRecords';
import { ExerciseChart } from './detail/ExerciseChart';
import { ExerciseFigures } from './detail/ExerciseFigures';
import { ExerciseNotesSection } from './detail/ExerciseNotesSection';
import { ExerciseMuscles } from './detail/ExerciseMuscles';
import { ListRecords } from './detail/ListRecords';
import { ListSteps } from './detail/ListSteps';
import { OneRepMax } from './detail/OneRepMax';
import { RepRecords } from './detail/RepRecords';
import { SessionHistory } from './detail/SessionHistory';
import { TrendFacts } from './detail/TrendFacts';
import { ProgressReference } from './detail/ProgressReference';
import { ExerciseMenu } from './ExerciseMenu';
import { EditOwnExercise } from './OwnExerciseActions';
import { t } from '../../text/text';

/** As the log names it, or the catalogue before it loads. */
const nameOf = (data: ExerciseProgress | undefined, known: CatalogExercise | undefined) =>
  data?.name ?? known?.name;

/** Its muscles, and what it is when it is not one of the library. */
const aboutOf = (known: CatalogExercise | undefined): string =>
  [
    (known?.primary_muscles ?? []).map(muscleWord).join(', '),
    known?.source === 'own' && t('Your exercise'),
    known?.is_archived && t('Archived'),
  ]
    .filter(Boolean)
    .join(' · ');

/** One exercise: how it goes over the period, its records, rep records and every session. */
export function ExercisePage() {
  const { id = '' } = useParams();
  const { period, link } = usePeriod();
  const known = useExerciseCatalog().byId.get(id);
  const query = useStats<ExerciseProgress>(
    `/v1/stats/exercises/${encodeURIComponent(id)}`,
    periodQuery(period),
  );
  const data = query.data;
  const isTrained = data !== undefined && data.sessions.length > 0;
  const about = aboutOf(known);
  return (
    <>
      <PageHeader
        eyebrow={t('Exercise')}
        title={nameOf(data, known) ?? (query.isPending ? '' : UNKNOWN_EXERCISE)}
        desktopMeta={about}
        subtitle={about || undefined}
        back={
          <Link
            to={link('/progress?view=exercises')}
            className="link inline-flex items-center gap-1 text-sm"
          >
            <ArrowLeft size={14} /> {t('Exercises')}
          </Link>
        }
        actions={known && !known.is_archived ? <Actions exercise={known} /> : undefined}
      />
      {isTrained && (
        <StatsBar dates={data.period} isLoading={query.isPlaceholderData} tabs="none" />
      )}
      {query.isPending ? (
        <PageLoader label={t('Loading exercise…')} />
      ) : query.isError ? (
        <ErrorState error={query.error} onRetry={() => void query.refetch()} />
      ) : (
        <Columns data={query.data} known={known} isTrained={isTrained} />
      )}
    </>
  );
}

function Actions({ exercise }: { exercise: CatalogExercise }) {
  return (
    <>
      {exercise.source === 'own' && <EditOwnExercise exercise={exercise} />}
      <ExerciseMenu exercise={exercise} />
    </>
  );
}

/**
 * How it is done heads the page of an exercise not trained yet, and any page with one column, as
 * the app has it; beside the charts of a trained one it is in the side column.
 */
function Columns({
  data,
  known,
  isTrained,
}: {
  data: ExerciseProgress;
  known: CatalogExercise | undefined;
  isTrained: boolean;
}) {
  const isAbove = !useTwoColumns() || !isTrained;
  const about = (
    <AboutExercise
      key={`about ${data.exercise_id}`}
      id={data.exercise_id}
      known={known}
      startsOpen={!isTrained}
      isWide={isAbove}
    />
  );
  return (
    <PageColumns
      main={
        <>
          {isAbove && about}
          {isTrained ? <Trained data={data} /> : <NotTrained />}
        </>
      }
      aside={<Aside data={data} known={known} about={isAbove ? null : about} />}
    />
  );
}

function NotTrained() {
  return (
    <EmptyState
      icon={<Dumbbell />}
      title={t('Not trained yet')}
      body={t('Its records, rep records and history show here once a set is logged.')}
    />
  );
}

/** Whether its sets are a weight and reps, which a max can be estimated from. */
const isLoaded = (known: CatalogExercise | undefined): boolean =>
  [null, 'numeric'].includes(known?.input_mode ?? null);

function Trained({ data }: { data: ExerciseProgress }) {
  return (
    <>
      <ExerciseFigures data={data} />
      <ExerciseChart data={data} />
      {data.list_records && <ListSteps steps={data.list_records.steps} />}
      <SessionHistory data={data} />
    </>
  );
}

function Aside({
  data,
  known,
  about,
}: {
  data: ExerciseProgress;
  known: CatalogExercise | undefined;
  about: ReactNode;
}) {
  return (
    <>
      <TrendFacts data={data} />
      {about}
      <ExerciseNotesSection id={data.exercise_id} />
      <ExerciseMuscles known={known} muscles={data.muscles} />
      {data.list_records ? (
        <ListRecords records={data.list_records} />
      ) : (
        <>
          <AllRecords data={data} />
          <RepRecords data={data} />
        </>
      )}
      {isLoaded(known) && <OneRepMax key={`max ${data.exercise_id}`} data={data} />}
      <ProgressReference data={data} />
    </>
  );
}
