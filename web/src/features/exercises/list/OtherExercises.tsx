import { ChevronRight } from 'lucide-react';
import { useMemo } from 'react';
import { Link } from 'react-router-dom';
import type { CatalogExercise } from '../../../api/types';
import {
  groupExercises,
  type ExerciseGroup,
  type ExerciseGrouping,
} from '../../../catalog/exerciseIndex';
import { ExerciseThumb } from '../../../catalog/ExercisePicture';
import { equipmentWord, muscleWord } from '../../../catalog/shownWords';
import { MusclesWord } from '../../../figure/ExerciseFigure';
import { lacksText } from '../../../gyms/gymNow';
import type { GymReach } from '../../../gyms/useGyms';
import { useVisitState } from '../../../lib/useVisitState';
import { exercisePath, useOpens, type OpensOf } from '../../../stats/opens';
import { usePeriod } from '../../../stats/useStats';
import { cn } from '../../../ui/cn';
import { DataTable, type Column } from '../../../ui/DataTable';
import { Section } from '../../../ui/Section';
import { Segmented } from '../../../ui/Segmented';
import { useCut } from '../../../ui/useCut';
import { t } from '../../../text/text';
import { countOfExercises } from '../../../text/counts';

const musclesOf = (exercise: CatalogExercise) =>
  exercise.primary_muscles.map(muscleWord).join(', ');

/** Why it cannot be done in the gym trained at; null when it can. */
const missingHere = (exercise: CatalogExercise, reach: GymReach | null): string | null => {
  const lacks = reach?.lacks.get(exercise.id);
  return reach && lacks ? lacksText(reach.gym, lacks) : null;
};

const columnsOf = (opens: OpensOf, reach: GymReach | null): Column<CatalogExercise>[] => [
  {
    key: 'name',
    header: t('Exercise'),
    className: 'max-w-0 w-[45%] font-medium',
    cell: (exercise) => (
      <span className="flex items-center gap-2.5">
        <ExerciseThumb exercise={exercise} />
        <span className="min-w-0">
          <span className="block truncate">{exercise.name}</span>
          {missingHere(exercise, reach) && (
            <span className="block truncate text-xs font-normal text-mu">
              {missingHere(exercise, reach)}
            </span>
          )}
        </span>
      </span>
    ),
  },
  {
    key: 'muscles',
    header: t('Muscle'),
    className: 'max-w-0 w-[25%] truncate text-mu',
    cell: (exercise) => (
      <MusclesWord
        worked={{ primary: exercise.primary_muscles, secondary: exercise.secondary_muscles }}
        name={exercise.name}
        opens={opens.exercise(exercise.id)}
      >
        {musclesOf(exercise)}
      </MusclesWord>
    ),
  },
  {
    key: 'equipment',
    header: t('Equipment'),
    className: 'max-w-0 w-[20%] truncate text-mu',
    cell: (exercise) => (exercise.equipment ?? []).map(equipmentWord).join(', '),
  },
  {
    key: 'source',
    header: '',
    numeric: true,
    className: 'whitespace-nowrap text-mu',
    cell: (exercise) => exercise.source === 'own' && t('Your exercise'),
  },
];

const PAGE = 60;

/** The rows of a table, or of the phone's list; a long one shows its first rows and the rest. */
function Exercises({
  exercises,
  reach,
}: {
  exercises: readonly CatalogExercise[];
  reach: GymReach | null;
}) {
  const { link } = usePeriod();
  const opens = useOpens();
  const columns = useMemo(() => columnsOf(opens, reach), [opens, reach]);
  const { rows, more } = useCut(exercises, PAGE);
  return (
    <>
      <DataTable
        label={t('Exercises not trained yet')}
        columns={columns}
        rows={rows}
        rowKey={(exercise) => exercise.id}
        rowHref={(exercise) => link(exercisePath(exercise.id))}
      />
      <ul className="lg:hidden">
        {rows.map((exercise) => (
          <PhoneRow
            key={exercise.id}
            exercise={exercise}
            to={link(exercisePath(exercise.id))}
            missing={missingHere(exercise, reach)}
          />
        ))}
      </ul>
      {more}
    </>
  );
}

function PhoneRow({
  exercise,
  to,
  missing,
}: {
  exercise: CatalogExercise;
  to: string;
  missing: string | null;
}) {
  const facts = [musclesOf(exercise), exercise.source === 'own' && t('Your exercise'), missing];
  return (
    <li className="border-b border-line">
      <Link to={to} className="flex items-center gap-3 py-2.5 text-sm">
        <ExerciseThumb exercise={exercise} />
        <span className="min-w-0 flex-1">
          <span className="block truncate font-medium">{exercise.name}</span>
          <span className="block truncate text-xs text-mu">
            {facts.filter(Boolean).join(' · ')}
          </span>
        </span>
        <ChevronRight size={16} className="shrink-0 text-li" aria-hidden />
      </Link>
    </li>
  );
}

const GROUPINGS = [
  { value: 'muscle', label: t('Muscle') },
  { value: 'alphabet', label: 'A–Z' },
] as const satisfies readonly { value: ExerciseGrouping; label: string }[];

/** The muscles or the letters the exercises are filed under; the picked one is shown below. */
function Directory({
  groups,
  grouping,
  picked,
  onPick,
}: {
  groups: readonly ExerciseGroup<CatalogExercise>[];
  grouping: ExerciseGrouping;
  picked: string | undefined;
  onPick: (title: string) => void;
}) {
  const nameOf = (title: string) =>
    grouping === 'alphabet' ? title : title === '' ? t('No muscle') : muscleWord(title);
  return (
    <div
      role="group"
      aria-label={grouping === 'alphabet' ? t('Letter') : t('Muscle')}
      className="flex flex-wrap gap-2 py-3 lg:gap-x-3 lg:gap-y-0"
    >
      {groups.map(({ title, exercises }) => (
        <button
          key={title}
          type="button"
          className={cn('chip', title === picked && 'chip-active')}
          aria-pressed={title === picked}
          onClick={() => onPick(title)}
        >
          {nameOf(title)} <span className="tabular-nums text-li">{exercises.length}</span>
        </button>
      ))}
    </div>
  );
}

/**
 * The exercises never trained: all of them, a muscle or a letter at a time; in the order of the
 * search when something is typed.
 */
export function OtherExercises({
  exercises,
  isRanked,
  muscles,
  reach,
}: {
  exercises: readonly CatalogExercise[];
  isRanked: boolean;
  /** The muscles looked for: each exercise is filed under the one it answers to. */
  muscles: readonly string[];
  reach: GymReach | null;
}) {
  const [grouping, setGrouping] = useVisitState<ExerciseGrouping>('grouping', 'muscle');
  const [title, setTitle] = useVisitState<string | null>('group', null);
  const groups = useMemo(
    () => (isRanked ? [] : groupExercises(exercises, grouping, muscles)),
    [exercises, grouping, muscles, isRanked],
  );
  const picked = groups.find((group) => group.title === title) ?? groups[0];
  return (
    <Section
      title={t('Not trained yet')}
      meta={countOfExercises(exercises.length)}
      actions={
        !isRanked && (
          <Segmented
            className="w-40 lg:w-auto"
            options={GROUPINGS}
            value={grouping}
            onChange={setGrouping}
          />
        )
      }
    >
      {groups.length > 1 && (
        <Directory {...{ groups, grouping }} picked={picked?.title} onPick={setTitle} />
      )}
      <Exercises
        key={`${grouping} ${picked?.title}`}
        exercises={picked?.exercises ?? exercises}
        reach={reach}
      />
    </Section>
  );
}
