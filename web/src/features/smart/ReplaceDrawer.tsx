import { useQuery } from '@tanstack/react-query';
import { Search } from 'lucide-react';
import { useState } from 'react';
import type { SmartLift, SmartSubstitutes, SmartWorkout } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { ExerciseThumb } from '../../catalog/ExercisePicture';
import { equipmentWord, muscleWord } from '../../catalog/shownWords';
import { ExercisePicker } from '../../editor/ExercisePicker';
import { Drawer } from '../../ui/Overlay';
import { ErrorState, Spinner } from '../../ui/States';
import { t } from '../../text/text';

type StandIn = SmartSubstitutes['exercises'][number];

function StandInRow({ exercise, onPick }: { exercise: StandIn; onPick: () => void }) {
  const { name, primary_muscles: muscles, equipment, trained } = exercise;
  const facts = [muscles.map(muscleWord).join(', '), ...equipment.slice(0, 1).map(equipmentWord)];
  return (
    <button
      type="button"
      className="flex min-h-12 w-full items-center gap-3 rounded-control px-2 py-1.5 text-left hover:bg-hover"
      onClick={onPick}
    >
      <ExerciseThumb exercise={exercise} />
      <span className="min-w-0 flex-1">
        <span className="block truncate text-sm font-medium">{name}</span>
        <span className="block truncate text-xs text-mu">{facts.filter(Boolean).join(' · ')}</span>
      </span>
      {trained && <span className="shrink-0 text-xs text-mu">{t('Trained')}</span>}
    </button>
  );
}

/** What to do instead of an exercise: what is most like it here first, else anything. */
export function ReplaceDrawer({
  lift,
  workout,
  onReplace,
  onClose,
}: {
  lift: SmartLift;
  workout: SmartWorkout;
  onReplace: (exerciseId: string) => void;
  onClose: () => void;
}) {
  const { api } = useAuth();
  const [isBrowsing, setIsBrowsing] = useState(false);
  const body = { plan: workout.plan, slot_id: lift.slot_id };
  const { data, isPending, isError, error, refetch } = useQuery({
    queryKey: ['smart-substitutes', body],
    queryFn: () => api.post<SmartSubstitutes>('/v1/smart-workout/substitutes', body),
    gcTime: 0,
  });
  const pick = (exerciseId: string) => {
    onReplace(exerciseId);
    onClose();
  };
  if (isBrowsing)
    return (
      <ExercisePicker
        open
        title={t('Replace {name}', { name: lift.name })}
        onClose={() => setIsBrowsing(false)}
        onPick={({ id }) => pick(id)}
      />
    );
  return (
    <Drawer open title={t('Replace {name}', { name: lift.name })} onClose={onClose}>
      {isPending && <Spinner />}
      {isError && <ErrorState error={error} onRetry={() => void refetch()} />}
      <div className="-mx-2">
        {data?.exercises.map((exercise) => (
          <StandInRow
            key={exercise.exercise_id}
            exercise={exercise}
            onPick={() => pick(exercise.exercise_id)}
          />
        ))}
        {data?.exercises.length === 0 && (
          <p className="px-2 py-2 text-sm text-mu">
            {t('Nothing for this muscle is possible here.')}
          </p>
        )}
      </div>
      <button
        type="button"
        className="btn btn-ghost -ml-3 mt-3"
        onClick={() => setIsBrowsing(true)}
      >
        <Search size={16} aria-hidden /> {t('Choose from library')}
      </button>
    </Drawer>
  );
}
