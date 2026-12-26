import { useQuery } from '@tanstack/react-query';
import { MapPinOff, Search } from 'lucide-react';
import { useState } from 'react';
import type { ExerciseAlternative, ExerciseAlternatives, LiveExercise } from '../../../api/types';
import { useAuth } from '../../../auth/AuthProvider';
import { ExerciseThumb } from '../../../catalog/ExercisePicture';
import { equipmentWord, muscleWord } from '../../../catalog/shownWords';
import { ExercisePicker } from '../../../editor/ExercisePicker';
import { lacksText } from '../../../gyms/gymNow';
import type { PickedExercise } from '../../../live/planProjection';
import { cn } from '../../../ui/cn';
import { NoticeLine } from '../../../ui/NoticeLine';
import { Drawer } from '../../../ui/Overlay';
import { Segmented } from '../../../ui/Segmented';
import { ErrorState, Spinner } from '../../../ui/States';
import { useLivePage } from '../livePageContext';
import { t } from '../../../text/text';

/** An exercise to do instead, listed by the server or picked from the library. */
type Choice = Omit<ExerciseAlternative, 'trained' | 'missing'> &
  Partial<Pick<ExerciseAlternative, 'trained' | 'missing'>>;

const asPicked = ({ exercise_id: id, name, equipment, primary_muscles }: Choice) => ({
  ...{ id, name, equipment, primary_muscles },
});

function ChoiceRow({
  choice,
  tag,
  gym,
  picked,
  onPick,
}: {
  choice: Choice;
  tag: string | null;
  gym: string | null;
  picked: boolean;
  /** Left out for what is done now: there is nothing to swap it for. */
  onPick?: () => void;
}) {
  const { missing = [], primary_muscles, equipment } = choice;
  const facts = [
    primary_muscles.map(muscleWord).join(', '),
    ...equipment.slice(0, 1).map(equipmentWord),
  ];
  const isMissing = gym !== null && missing.length > 0;
  return (
    <label
      className={cn(
        'flex min-h-12 items-center gap-3 rounded-control px-2 py-1.5',
        onPick && 'cursor-pointer hover:bg-hover',
        picked && 'bg-hover',
      )}
    >
      <input
        type="radio"
        name="swap-for"
        className="h-4 w-4 shrink-0 accent-[var(--ac)]"
        checked={picked}
        disabled={!onPick}
        onChange={() => onPick?.()}
      />
      <ExerciseThumb exercise={choice} className="h-9 w-9" />
      <span className="min-w-0 flex-1">
        <span className="block truncate text-sm font-medium">{choice.name}</span>
        <span className={cn('block truncate text-xs', isMissing ? 'text-am' : 'text-mu')}>
          {isMissing ? lacksText(gym, missing) : facts.filter(Boolean).join(' · ')}
        </span>
      </span>
      {tag && <span className="shrink-0 text-xs text-mu">{tag}</span>}
    </label>
  );
}

interface ChoicesProps {
  found: ExerciseAlternatives;
  /** One picked from the library, listed with the others. */
  extra: Choice | null;
  picked: string | null;
  onPick: (choice: Choice) => void;
}

function Choices({ found, extra, picked, onPick }: ChoicesProps) {
  const gym = found.gym?.name ?? null;
  const row = (choice: Choice, tag: string | null) => (
    <ChoiceRow
      key={choice.exercise_id}
      {...{ choice, tag, gym }}
      picked={picked === choice.exercise_id}
      onPick={() => onPick(choice)}
    />
  );
  const isEmpty = found.planned.length === 0 && found.suggested.length === 0;
  const { current } = found;
  return (
    <div className="-mx-2">
      {current && <ChoiceRow choice={current} tag={t('Now')} gym={gym} picked={false} />}
      {found.planned.map((choice) =>
        row(choice, choice.exercise_id === found.original_exercise_id ? t('Program') : null),
      )}
      {extra && row(extra, null)}
      {isEmpty && (
        <p className="px-2 py-2 text-sm text-mu">
          {gym === null
            ? t('The plan has no alternatives for this exercise.')
            : t('Nothing for this muscle is possible here.')}
        </p>
      )}
      {found.suggested.length > 0 && (
        <>
          <h3 className="px-2 pb-1 pt-4 text-[13px] font-semibold text-mu">
            {gym === null ? t('Same muscle') : t('Possible at {gym}', { gym })}
          </h3>
          {found.suggested.map((choice) => row(choice, choice.trained ? t('Trained') : null))}
        </>
      )}
    </div>
  );
}

function useAlternatives(exercise: LiveExercise) {
  const { api } = useAuth();
  const { workout } = useLivePage();
  const slotId = exercise.slot_id ?? '';
  return useQuery({
    queryKey: ['alternatives', workout.id, slotId, exercise.exercise_id],
    queryFn: () =>
      api.get<ExerciseAlternatives>(
        `/v1/workouts/${encodeURIComponent(workout.id)}/alternatives?slot_id=${encodeURIComponent(slotId)}`,
      ),
    staleTime: 0,
  });
}

const NOTHING_FOUND: ExerciseAlternatives = {
  ...{ gym: null, original_exercise_id: null, current: null },
  ...{ planned: [], suggested: [] },
};

type Reach = 'today' | 'lasting';

interface SwapFooterProps {
  /** Whether the plan the exercise comes from can take the swap. */
  canLast: boolean;
  reach: Reach;
  onReach: (reach: Reach) => void;
  onSwap: (() => void) | null;
}

function SwapFooter({ canLast, reach, onReach, onSwap }: SwapFooterProps) {
  return (
    <>
      {canLast && (
        <Segmented
          className="mr-auto max-lg:w-full"
          options={[
            { value: 'today', label: t('This workout') },
            { value: 'lasting', label: t('From now on') },
          ]}
          value={reach}
          onChange={onReach}
        />
      )}
      <button
        type="button"
        className="btn btn-primary max-lg:w-full"
        disabled={onSwap === null}
        onClick={() => onSwap?.()}
      >
        {t('Swap')}
      </button>
    </>
  );
}

/** What is done now cannot be done in the gym the lifter trains at. */
function MissingHere({ found }: { found: ExerciseAlternatives }) {
  const missing = found.current?.missing ?? [];
  if (!found.gym || missing.length === 0) return null;
  return (
    <NoticeLine icon={MapPinOff} tone="warn" ruled className="mb-2">
      {lacksText(found.gym.name, missing)}
    </NoticeLine>
  );
}

interface SwapDrawerProps {
  exercise: LiveExercise;
  onSwap: (picked: PickedExercise, lasting: boolean) => void;
  onClose: () => void;
}

function useChoice(exercise: LiveExercise, found: ExerciseAlternatives) {
  const [picked, setPicked] = useState<Choice | null>(null);
  const [extra, setExtra] = useState<Choice | null>(null);
  const listed = [...found.planned, ...found.suggested];
  const pickFromLibrary = (choice: Choice) => {
    if (choice.exercise_id === exercise.exercise_id) return;
    if (!listed.some((other) => other.exercise_id === choice.exercise_id)) setExtra(choice);
    setPicked(choice);
  };
  return { picked, setPicked, extra, pickFromLibrary };
}

/** What to do in a slot instead of its exercise, for this workout or from now on. */
export function SwapDrawer({ exercise, onSwap, onClose }: SwapDrawerProps) {
  const query = useAlternatives(exercise);
  const found = query.data ?? NOTHING_FOUND;
  const { picked, setPicked, extra, pickFromLibrary } = useChoice(exercise, found);
  const [reach, setReach] = useState<Reach>('today');
  const [isBrowsing, setIsBrowsing] = useState(false);
  const canLast = exercise.lasting !== null;
  const swap = picked && (() => onSwap(asPicked(picked), canLast && reach === 'lasting'));
  return (
    <>
      <Drawer
        open={!isBrowsing}
        title={t('Swap exercise')}
        subtitle={t('Instead of {name}', { name: exercise.name ?? t('this exercise') })}
        onClose={onClose}
        footer={<SwapFooter {...{ canLast, reach, onReach: setReach, onSwap: swap }} />}
      >
        <MissingHere found={found} />
        {query.isPending && <Spinner />}
        {query.isError && <ErrorState error={query.error} onRetry={() => void query.refetch()} />}
        {(query.data || extra) && (
          <Choices {...{ found, extra, picked: picked?.exercise_id ?? null, onPick: setPicked }} />
        )}
        <button
          type="button"
          className="btn btn-ghost -ml-3 mt-3"
          onClick={() => setIsBrowsing(true)}
        >
          <Search size={16} aria-hidden /> {t('Choose from library')}
        </button>
      </Drawer>
      <ExercisePicker
        open={isBrowsing}
        title={t('Swap for')}
        onClose={() => setIsBrowsing(false)}
        onPick={({ id, ...known }) => {
          setIsBrowsing(false);
          pickFromLibrary({ exercise_id: id, ...known });
        }}
      />
    </>
  );
}
