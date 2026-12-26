import {
  ArrowDown,
  ArrowLeftRight,
  ArrowUp,
  History,
  ListChecks,
  Play,
  RotateCcw,
  StickyNote,
  Timer,
  Trash2,
  X,
} from 'lucide-react';
import type { LiveExercise } from '../../api/types';
import { useHasMovement } from '../../catalog/ExercisePicture';
import { useExerciseCatalog } from '../../catalog/useExerciseCatalog';
import { isClosed, isComplete } from '../../live/types';
import { ConfirmDialog } from '../../ui/ConfirmDialog';
import type { MenuItem } from '../../ui/Menu';
import { useLivePage } from './livePageContext';
import { t } from '../../text/text';

export type Question = 'reset' | 'remove' | null;

const loggedIn = (exercise: LiveExercise) =>
  exercise.lines.filter((line) => line.logged !== null).length;

/** The places of the exercises with this one moved by a step. */
function moved(places: string[], place: string, step: 1 | -1): string[] {
  const at = places.indexOf(place);
  const next = [...places];
  next.splice(at, 1);
  next.splice(at + step, 0, place);
  return next;
}

/** What the plan says of the exercise, and how it is done. */
function usePlanItems(exercise: LiveExercise, edit: readonly MenuItem[]): MenuItem[] {
  const { openSwap, openSets, openMovement } = useLivePage();
  const known = useExerciseCatalog().byId.get(exercise.exercise_id);
  const canShow = useHasMovement(known);
  const planned: MenuItem[] = [
    {
      ...{ label: t('Swap exercise'), icon: <ArrowLeftRight size={14} /> },
      onSelect: () => openSwap(exercise),
    },
    {
      ...{ label: t('Edit sets'), icon: <ListChecks size={14} /> },
      onSelect: () => openSets(exercise),
    },
  ];
  const movement: MenuItem = {
    ...{ label: t('Show the movement'), icon: <Play size={14} /> },
    onSelect: () => openMovement(exercise),
  };
  return [...(exercise.slot === null ? [] : planned), ...edit, ...(canShow ? [movement] : [])];
}

function useMoveItems(exercise: LiveExercise): MenuItem[] {
  const { workout, training } = useLivePage();
  const places = workout.exercises.map((each) => each.place);
  const at = places.indexOf(exercise.place);
  const move = (step: 1 | -1) => training.order(moved(places, exercise.place, step));
  return [
    {
      ...{ label: t('Move up'), icon: <ArrowUp size={14} />, ruled: true },
      ...{ disabled: at <= 0, onSelect: () => move(-1) },
    },
    {
      ...{ label: t('Move down'), icon: <ArrowDown size={14} /> },
      ...{ disabled: at >= places.length - 1, onSelect: () => move(1) },
    },
  ];
}

/** What can be done with an exercise of the workout. */
export function useExerciseItems(
  exercise: LiveExercise,
  ask: (question: Question) => void,
  /** What changes the exercise itself, for one of the lifter's own. */
  edit: readonly MenuItem[],
): MenuItem[] {
  const { training, choose, openHistory, openNotes } = useLivePage();
  const planItems = usePlanItems(exercise, edit);
  const moveItems = useMoveItems(exercise);
  const closed = isClosed(exercise);
  const skip: MenuItem = {
    ...{ label: t('Skip exercise'), icon: <X size={14} /> },
    onSelect: () => training.skip(exercise),
  };
  return [
    ...planItems,
    { label: t('Notes'), icon: <StickyNote size={14} />, onSelect: () => openNotes(exercise) },
    { label: t('History'), icon: <History size={14} />, onSelect: () => openHistory(exercise) },
    {
      ...{ label: t('Start rest timer'), icon: <Timer size={14} /> },
      onSelect: () => {
        choose(exercise.key);
        training.startRest(exercise);
      },
    },
    ...(closed || isComplete(exercise) ? [] : [skip]),
    ...moveItems,
    {
      ...{ label: t('Reset'), icon: <RotateCcw size={14} />, ruled: true },
      ...{ disabled: loggedIn(exercise) === 0 && !closed, onSelect: () => ask('reset') },
    },
    {
      ...{ label: t('Remove from workout'), icon: <Trash2 size={14} />, danger: true },
      disabled: !exercise.removable,
      onSelect: () => (loggedIn(exercise) > 0 ? ask('remove') : training.removeExercise(exercise)),
    },
  ];
}

/** What is asked before something logged is thrown away. */
export function Questions({
  exercise,
  question,
  onClose,
}: {
  exercise: LiveExercise;
  question: Question;
  onClose: () => void;
}) {
  const { training } = useLivePage();
  const logged = loggedIn(exercise);
  const done = (work: (exercise: LiveExercise) => void) => () => {
    work(exercise);
    onClose();
  };
  return (
    <>
      <ConfirmDialog
        open={question === 'reset'}
        title={t('Reset this exercise?')}
        body={t('Its logged sets in this workout will be removed.')}
        confirmLabel={t('Reset')}
        danger
        onConfirm={done(training.reset)}
        onCancel={onClose}
      />
      <ConfirmDialog
        open={question === 'remove'}
        title={t('Remove {name}?', { name: exercise.name ?? t('this exercise') })}
        body={t(
          '{count, plural, one{{count} logged set will be discarded.} other{{count} logged sets will be discarded.}}',
          { count: logged },
        )}
        confirmLabel={t('Remove')}
        danger
        onConfirm={done(training.removeExercise)}
        onCancel={onClose}
      />
    </>
  );
}
