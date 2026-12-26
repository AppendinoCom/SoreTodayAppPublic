import { Check, Info, Plus } from 'lucide-react';
import { useMemo, useState, type ReactNode } from 'react';
import { Link } from 'react-router-dom';
import type { CatalogExercise } from '../api/types';
import { ExerciseFilterFields, ExerciseSearch, GymOnly } from '../catalog/ExerciseFilterBar';
import {
  ANY_EXERCISE,
  exerciseIndex,
  findExercises,
  recentExercises,
  type ExerciseFilter,
  type ExerciseIndex,
} from '../catalog/exerciseIndex';
import { ExerciseThumb } from '../catalog/ExercisePicture';
import { equipmentWord, muscleWord } from '../catalog/shownWords';
import { canonicalMuscle } from '../catalog/muscles';
import { OwnExerciseDialog } from '../catalog/OwnExerciseDialog';
import { asCatalogExercise, blankOwnExercise } from '../catalog/ownExercise';
import { useExerciseCatalog } from '../catalog/useExerciseCatalog';
import { useTrained } from '../catalog/useTrained';
import { useGymReach } from '../gyms/useGyms';
import { exercisePath } from '../stats/opens';
import { Modal } from '../ui/Overlay';
import { EmptyState, Spinner } from '../ui/States';
import { t } from '../text/text';

interface ExercisePickerProps {
  open: boolean;
  title?: string | undefined;
  initialQuery?: string | undefined;
  /** The muscles it opens narrowed to. */
  initialMuscles?: readonly string[] | undefined;
  onPick: (exercise: CatalogExercise) => void;
  onClose: () => void;
  /** Stays open after a pick, to add several in a row; the page closes it otherwise. */
  stayOpen?: boolean | undefined;
  /** Only exercises of the bundled library, all of them, to say which one another one is. */
  isLibraryOnly?: boolean | undefined;
}

const PAGE = 60;

interface RowsProps {
  /** How many times each was added since the library was opened. */
  added: ReadonlyMap<string, number>;
  onPick: (exercise: CatalogExercise) => void;
}

function ExerciseRow({ exercise, added, onPick }: RowsProps & { exercise: CatalogExercise }) {
  const times = added.get(exercise.id) ?? 0;
  const facts = [
    exercise.primary_muscles.map(muscleWord).join(', ') || t('No muscle listed'),
    ...exercise.equipment.slice(0, 1).map(equipmentWord),
  ];
  return (
    <li className="flex items-center rounded-2xl hover:bg-seg lg:rounded-control lg:hover:bg-hover">
      <button
        type="button"
        className="flex min-w-0 flex-1 items-center gap-3 px-2 py-1.5 text-left"
        onClick={() => onPick(exercise)}
      >
        <ExerciseThumb exercise={exercise} className="h-10 w-10" />
        <span className="min-w-0 flex-1">
          <span className="block truncate text-sm font-medium">{exercise.name}</span>
          <span className="block truncate text-xs text-mu">{facts.join(' · ')}</span>
        </span>
        {times > 0 && (
          <span className="flex shrink-0 items-center gap-1 text-xs text-gr">
            <Check size={13} aria-hidden />{' '}
            {times > 1 ? t('Added {times}×', { times }) : t('Added')}
          </span>
        )}
        {exercise.source !== 'library' && (
          <span className="shrink-0 text-xs text-mu">
            {exercise.source === 'own' ? t('Own') : t('Program')}
          </span>
        )}
      </button>
      {/* In a tab of its own: what is being picked for stays as it is. */}
      <Link
        to={exercisePath(exercise.id)}
        target="_blank"
        className="btn btn-ghost btn-icon shrink-0 text-li hover:text-tx"
        aria-label={t('Details of {name}', { name: exercise.name })}
        title={t('Exercise details')}
      >
        <Info size={15} aria-hidden />
      </Link>
    </li>
  );
}

const Heading = ({ children }: { children: ReactNode }) => (
  <h3 className="px-2 pb-1 pt-2 text-xs text-mu">{children}</h3>
);

/** What passes the filter, a page at a time; what was trained last stands before it all. */
function Results({
  index,
  filter,
  trained,
  ...rows
}: RowsProps & {
  index: ExerciseIndex<CatalogExercise>;
  filter: ExerciseFilter;
  trained: ReadonlyMap<string, string>;
}) {
  const [shown, setShown] = useState(PAGE);
  const found = useMemo(() => findExercises(index, filter), [index, filter]);
  const isOpen =
    filter.query.trim() === '' && filter.muscles.length + filter.equipment.length === 0;
  const recent = useMemo(
    () => (isOpen ? recentExercises(index, trained, filter.lacks) : []),
    [isOpen, index, trained, filter.lacks],
  );
  if (found.length === 0)
    return (
      <EmptyState title={t('No exercise matches')} body={t('Try fewer words or another filter.')} />
    );
  const others = found.filter((exercise) => !recent.includes(exercise));
  const list = (exercises: readonly CatalogExercise[]) => (
    <ul className="space-y-0.5">
      {exercises.map((exercise) => (
        <ExerciseRow key={exercise.id} exercise={exercise} {...rows} />
      ))}
    </ul>
  );
  return (
    <>
      {recent.length > 0 && (
        <>
          <Heading>{t('Recent')}</Heading>
          {list(recent)}
          <Heading>{t('Other exercises')}</Heading>
        </>
      )}
      {list(others.slice(0, shown))}
      {others.length > shown && (
        <p className="py-3 text-center text-xs text-mu">
          {t('{shown} of {total}.', { shown, total: others.length })}{' '}
          <button type="button" className="link" onClick={() => setShown(shown + PAGE)}>
            {t('Show more')}
          </button>
        </p>
      )}
    </>
  );
}

/** What the picker looks through and by what. */
function usePicker(initial: Partial<ExerciseFilter>, isLibraryOnly: boolean) {
  const catalog = useExerciseCatalog();
  const { exercises } = catalog;
  const trained = useTrained(!isLibraryOnly);
  const reach = useGymReach();
  const [filter, setFilter] = useState({ ...ANY_EXERCISE, ...initial });
  const [inGym, setInGym] = useState(false);
  const index = useMemo(
    () =>
      isLibraryOnly
        ? exerciseIndex(exercises.filter(({ source }) => source === 'library'))
        : exerciseIndex(exercises, new Set(trained.keys())),
    [exercises, trained, isLibraryOnly],
  );
  const asked = useMemo(
    () => ({ ...filter, lacks: inGym ? (reach?.lacks ?? null) : null }),
    [filter, inGym, reach],
  );
  const change = (next: Partial<ExerciseFilter>) => setFilter((old) => ({ ...old, ...next }));
  return {
    catalog,
    trained,
    index,
    filter: asked,
    change,
    gym: reach?.gym ?? null,
    inGym,
    setInGym,
  };
}

/** The search, the filters and what they find, over the loaded library. */
function PickerBody({
  initial,
  isLibraryOnly,
  onQuery,
  ...rows
}: RowsProps & {
  initial: Partial<ExerciseFilter>;
  isLibraryOnly: boolean;
  onQuery: (query: string) => void;
}) {
  const picker = usePicker(initial, isLibraryOnly);
  const { catalog, index, trained, filter, inGym } = picker;
  const change = (next: Partial<ExerciseFilter>) => {
    picker.change(next);
    if (next.query !== undefined) onQuery(next.query);
  };
  const { query, muscles, equipment } = filter;
  return (
    <>
      <div className="sticky -top-4 z-10 -mx-5 -mt-4 mb-2 space-y-2 border-b border-divider bg-card px-5 pb-3 pt-4">
        <ExerciseSearch autoFocus query={query} onChange={change} />
        <div className="grid grid-cols-2 gap-2">
          <ExerciseFilterFields index={index} filter={filter} onChange={change} />
        </div>
        {!isLibraryOnly && (
          <GymOnly
            gym={picker.gym}
            checked={inGym}
            onChange={picker.setInGym}
            className="-mb-1.5"
          />
        )}
      </div>
      {catalog.isLoading ? (
        <div className="flex items-center justify-center gap-2 py-10 text-sm text-mu">
          <Spinner /> {t('Loading the exercise library…')}
        </div>
      ) : catalog.isError ? (
        <EmptyState
          title={t('The exercise library could not be loaded')}
          body={t('Check your connection and try again.')}
        />
      ) : (
        <Results
          key={JSON.stringify([query, muscles, equipment, inGym])}
          {...{ index, trained, filter }}
          {...rows}
        />
      )}
    </>
  );
}

/** The library to pick from; mounted while open, so each opening starts afresh. */
function PickerDialog(props: ExercisePickerProps) {
  const { title = t('Pick an exercise'), initialQuery = '', onPick, onClose, stayOpen } = props;
  const [query, setQuery] = useState(initialQuery);
  const [creating, setCreating] = useState(false);
  const [added, setAdded] = useState<ReadonlyMap<string, number>>(new Map());
  const pick = (exercise: CatalogExercise) => {
    onPick(exercise);
    if (stayOpen) setAdded(new Map(added).set(exercise.id, (added.get(exercise.id) ?? 0) + 1));
  };
  if (creating) {
    return (
      <OwnExerciseDialog
        initial={{ ...blankOwnExercise, name: query.trim() }}
        onClose={() => setCreating(false)}
        onSaved={(exercise) => {
          setCreating(false);
          pick(asCatalogExercise(exercise));
        }}
      />
    );
  }
  const footer = (stayOpen || !props.isLibraryOnly) && (
    <>
      {!props.isLibraryOnly && (
        <button type="button" className="btn btn-ghost" onClick={() => setCreating(true)}>
          <Plus size={16} aria-hidden /> {t('New exercise')}
        </button>
      )}
      {stayOpen && (
        <button type="button" className="btn btn-secondary" onClick={onClose}>
          {t('Done')}
        </button>
      )}
    </>
  );
  return (
    <Modal open title={title} onClose={onClose} footer={footer}>
      <PickerBody
        initial={{ query, muscles: (props.initialMuscles ?? []).map(canonicalMuscle) }}
        isLibraryOnly={props.isLibraryOnly ?? false}
        onQuery={setQuery}
        added={added}
        onPick={pick}
      />
    </Modal>
  );
}

export function ExercisePicker(props: ExercisePickerProps) {
  return props.open ? <PickerDialog {...props} /> : null;
}
