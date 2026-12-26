import { Dumbbell, Plus } from 'lucide-react';
import { useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import type { CatalogExercise, ExercisesOverTime } from '../../api/types';
import { ExerciseFilterFields, ExerciseSearch, GymOnly } from '../../catalog/ExerciseFilterBar';
import {
  exerciseIndex,
  findExercises,
  type ExerciseIndex,
  type ExerciseScope,
} from '../../catalog/exerciseIndex';
import { blankOwnExercise } from '../../catalog/ownExercise';
import { OwnExerciseDialog } from '../../catalog/OwnExerciseDialog';
import { useExerciseCatalog } from '../../catalog/useExerciseCatalog';
import { useGymReach } from '../../gyms/useGyms';
import { useVisitState } from '../../lib/useVisitState';
import { exercisePath } from '../../stats/opens';
import { periodQuery } from '../../stats/period';
import { StatsBar } from '../../stats/StatsBar';
import { usePeriod, useStats } from '../../stats/useStats';
import { SelectField } from '../../ui/Fields';
import { EmptyState, ErrorState, PageLoader } from '../../ui/States';
import {
  catalogFilter,
  isFiltered,
  NO_PAGE_FILTER,
  otherExercises,
  trainedExercises,
  type PageFilter,
} from './exerciseView';
import { OtherExercises } from './list/OtherExercises';
import { TrainedTable } from './list/TrainedTable';
import { t } from '../../text/text';

/** The Exercises page: how every trained exercise goes, and the rest of the library to browse. */
export function ExerciseList() {
  const { period } = usePeriod();
  const catalog = useExerciseCatalog();
  const query = useStats<ExercisesOverTime>('/v1/stats/exercises', periodQuery(period));
  return (
    <>
      <StatsBar dates={query.data?.period} isLoading={query.isPlaceholderData} tabs="none" />
      {catalog.isLoading || query.isPending ? (
        <PageLoader label={t('Loading exercises…')} />
      ) : catalog.isError || query.isError ? (
        <ErrorState error={query.error} onRetry={() => void query.refetch()} />
      ) : (
        <Exercises data={query.data} catalog={catalog} />
      )}
    </>
  );
}

/** What the filter finds, the trained apart from the rest, and how many the gym leaves out. */
function useFound(
  data: ExercisesOverTime,
  { exercises, byId }: ReturnType<typeof useExerciseCatalog>,
  filter: PageFilter,
) {
  const reach = useGymReach();
  const index = useMemo(
    () => exerciseIndex(exercises, new Set(data.exercises.map((row) => row.exercise_id))),
    [exercises, data.exercises],
  );
  const found = useMemo(() => {
    const asked = catalogFilter(filter, reach?.lacks ?? null);
    const inGym = findExercises(index, asked).length;
    return {
      trained: trainedExercises(data.exercises, byId, asked),
      others: otherExercises(index, asked),
      outside: findExercises(index, { ...asked, lacks: null }).length - inGym,
    };
  }, [data.exercises, byId, index, filter, reach]);
  return { ...found, index, reach };
}

function Exercises({
  data,
  catalog,
}: {
  data: ExercisesOverTime;
  catalog: ReturnType<typeof useExerciseCatalog>;
}) {
  const [filter, setFilter] = useVisitState('exercises', NO_PAGE_FILTER);
  const { trained, others, outside, index, reach } = useFound(data, catalog, filter);
  const change = (next: Partial<PageFilter>) => setFilter((old) => ({ ...old, ...next }));
  return (
    <div className="space-y-6">
      <Toolbar index={index} filter={filter} gym={reach?.gym ?? null} onChange={change} />
      {trained.length > 0 && (
        <TrainedTable rows={trained} period={data.period} pictures={catalog.byId} />
      )}
      {others.length > 0 && (
        <OtherExercises
          exercises={others}
          isRanked={filter.query.trim() !== ''}
          muscles={filter.muscles}
          reach={reach}
        />
      )}
      {trained.length + others.length === 0 && <NothingFound isSearch={isFiltered(filter)} />}
      {reach && (
        <OutsideGym gym={reach.gym} count={outside} onShowAll={() => change({ inGym: false })} />
      )}
    </div>
  );
}

const NothingFound = ({ isSearch }: { isSearch: boolean }) =>
  isSearch ? (
    <EmptyState title={t('No exercise found')} body={t('Try another name, muscle or equipment.')} />
  ) : (
    <EmptyState icon={<Dumbbell />} title={t('No exercises')} />
  );

/** Where the shown exercises come from, in the words of the app. */
const SCOPES: readonly { value: ExerciseScope; label: string }[] = [
  { value: 'all', label: t('All exercises') },
  { value: 'used', label: t('Used') },
  { value: 'mine', label: t('Mine') },
  { value: 'library', label: t('Library') },
];

function Toolbar({
  index,
  filter,
  gym,
  onChange,
}: {
  index: ExerciseIndex<CatalogExercise>;
  filter: PageFilter;
  gym: string | null;
  onChange: (change: Partial<PageFilter>) => void;
}) {
  return (
    <div className="grid grid-cols-2 items-center gap-3 lg:flex lg:flex-wrap lg:gap-2 wide:gap-3">
      <ExerciseSearch
        query={filter.query}
        onChange={onChange}
        className="col-span-2 min-w-0 flex-1 lg:max-w-xs lg:basis-40"
      />
      <ExerciseFilterFields
        index={index}
        filter={{ ...filter, lacks: null }}
        onChange={onChange}
        className="lg:w-[8.5rem] wide:w-40"
      />
      <SelectField
        label={t('Show')}
        isLabelHidden
        className="lg:w-[8.5rem] wide:w-40"
        value={filter.scope}
        options={SCOPES}
        onChange={({ target }) => onChange({ scope: target.value as ExerciseScope })}
      />
      <NewExerciseButton />
      <GymOnly
        gym={gym}
        checked={filter.inGym}
        onChange={(inGym) => onChange({ inGym })}
        className="col-span-2 lg:order-last lg:w-full"
      />
    </div>
  );
}

/** What the gym filter leaves out, and the way to see it. */
function OutsideGym({
  gym,
  count,
  onShowAll,
}: {
  gym: string;
  count: number;
  onShowAll: () => void;
}) {
  if (count === 0) return null;
  return (
    <p className="text-[13px] text-mu">
      {t('{count} more outside {gym}.', { count, gym })}{' '}
      <button type="button" className="link" onClick={onShowAll}>
        {t('Show all exercises')}
      </button>
    </p>
  );
}

function NewExerciseButton() {
  const navigate = useNavigate();
  const [open, setOpen] = useState(false);
  return (
    <>
      <button type="button" className="btn btn-secondary lg:ml-auto" onClick={() => setOpen(true)}>
        <Plus size={16} aria-hidden /> {t('New exercise')}
      </button>
      {open && (
        <OwnExerciseDialog
          initial={blankOwnExercise}
          onClose={() => setOpen(false)}
          onSaved={(exercise) => navigate(exercisePath(exercise.id))}
        />
      )}
    </>
  );
}
