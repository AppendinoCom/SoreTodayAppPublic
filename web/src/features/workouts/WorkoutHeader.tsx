import {
  ArrowLeft,
  CheckCircle2,
  ListPlus,
  Pause,
  Play,
  Plus,
  RotateCcw,
  Share,
  Trash2,
} from 'lucide-react';
import { Link } from 'react-router-dom';
import type { Workout, WorkoutSummary } from '../../api/types';
import { useWorkoutTitles } from '../../history/useWorkoutTitles';
import { formatDateTime } from '../../lib/format';
import { pauseStep } from '../../lib/workoutStatus';
import { StartButton } from '../../live/start/StartButton';
import { useStart } from '../../live/start/startContext';
import { livePath } from '../../live/types';
import { useWellnessFocus } from '../../prefs/useWellnessFocus';
import { Menu } from '../../ui/Menu';
import { PageHeader } from '../../ui/States';
import { useDesktop } from '../../ui/useDesktop';
import { ROUTINE_OFFER } from './summary/useRoutineOffer';
import { t } from '../../text/text';

/** Pause or Resume for a workout going on; nothing once it is finished. */
function PauseButton({
  workout,
  pending,
  onPause,
}: {
  workout: Workout;
  pending: boolean;
  onPause: (step: 'pause' | 'resume') => void;
}) {
  const step = pauseStep(workout);
  if (step === null) return null;
  const paused = step === 'resume';
  return (
    <button
      type="button"
      className="btn btn-secondary"
      disabled={pending}
      onClick={() => onPause(step)}
    >
      {paused ? <Play size={15} /> : <Pause size={15} />} {paused ? t('Resume') : t('Pause')}
    </button>
  );
}

/** Back into a workout going on; a finished one again, or one more set in it. */
function TrainActions({ workout, onLogSet }: { workout: Workout; onLogSet: () => void }) {
  const trains = useStart() !== null;
  if (workout.completed_at === null)
    return (
      trains && (
        <Link to={livePath(workout.id)} className="btn btn-primary">
          <Play size={15} /> {t('Continue workout')}
        </Link>
      )
    );
  return (
    <>
      <StartButton
        request={{ from: 'workout', workoutId: workout.id }}
        label={t('Do again')}
        className="btn btn-secondary"
      />
      <button type="button" className="btn btn-primary" onClick={onLogSet}>
        <Plus size={15} /> {t('Log set')}
      </button>
    </>
  );
}

/** What is done with a workout now and then, out of the way of training. */
function WorkoutMenu({ workout, routineOffer, ...on }: WorkoutHeaderProps) {
  const finished = workout.completed_at !== null;
  return (
    <Menu
      label={t('Options of the workout')}
      items={[
        ...(routineOffer
          ? [
              {
                label: ROUTINE_OFFER[routineOffer],
                icon: <ListPlus size={14} />,
                onSelect: on.onRoutine,
              },
            ]
          : []),
        ...(finished
          ? [{ label: t('Share workout'), icon: <Share size={14} />, onSelect: on.onShare }]
          : []),
        ...(finished
          ? [{ label: t('Reopen'), icon: <RotateCcw size={14} />, onSelect: on.onReopen }]
          : []),
        {
          ...{
            label: t('Delete workout'),
            icon: <Trash2 size={14} />,
            danger: true,
            ruled: finished,
          },
          onSelect: on.onDelete,
        },
      ]}
    />
  );
}

function WorkoutHeaderActions(props: WorkoutHeaderProps) {
  const { workout, finishPending, pausePending, onFinish, onPause, onLogSet } = props;
  return (
    <>
      <WorkoutMenu {...props} />
      <PauseButton workout={workout} pending={pausePending} onPause={onPause} />
      {workout.completed_at === null && (
        <button
          type="button"
          className="btn btn-secondary"
          disabled={finishPending}
          onClick={onFinish}
        >
          <CheckCircle2 size={15} /> {t('Finish workout')}
        </button>
      )}
      <TrainActions workout={workout} onLogSet={onLogSet} />
    </>
  );
}

interface WorkoutHeaderProps {
  workout: Workout;
  finishPending: boolean;
  pausePending: boolean;
  onBack: () => void;
  onReopen: () => void;
  onFinish: () => void;
  onPause: (step: 'pause' | 'resume') => void;
  onLogSet: () => void;
  onDelete: () => void;
  onShare: () => void;
  /** What it can do for the routines; null where nothing. */
  routineOffer: WorkoutSummary['routine_offer'];
  onRoutine: () => void;
}

export function WorkoutHeader(props: WorkoutHeaderProps) {
  const { workout, onBack } = props;
  const titles = useWorkoutTitles([workout]);
  // In Wellness focus it was opened from Home, which the phone calls Today.
  const isFromHome = useWellnessFocus();
  const home = useDesktop() ? t('Home') : t('Today');
  const position = titles.position(workout);
  // "Cycle 1 · Week 6 · The Essentials Program", as over the app's workout.
  const eyebrow = position
    ? [position, titles.programName(workout.program_id)].filter(Boolean).join(' · ')
    : undefined;
  return (
    <PageHeader
      eyebrow={eyebrow}
      title={titles.title(workout)}
      subtitle={formatDateTime(workout.started_at)}
      desktopMeta={[formatDateTime(workout.started_at), eyebrow].filter(Boolean).join(' · ')}
      back={
        <button
          type="button"
          className="link inline-flex items-center gap-1 text-sm"
          onClick={onBack}
        >
          <ArrowLeft size={14} /> {isFromHome ? home : t('All workouts')}
        </button>
      }
      actions={<WorkoutHeaderActions {...props} />}
    />
  );
}
