import { Play } from 'lucide-react';
import { Link } from 'react-router-dom';
import { livePath } from '../types';
import { useRunningWorkout } from '../useLiveWorkout';
import { useStart, type StartApi } from './startContext';
import { isSameTraining, type StartRequest } from './startRequest';
import { t } from '../../text/text';

interface StartButtonProps {
  request: StartRequest;
  label?: string;
  className?: string;
  disabled?: boolean;
  /** Why it is off. */
  title?: string | undefined;
  /** Hears that it was pressed, before anything begins. */
  onStart?: (() => void) | undefined;
}

function Start(props: StartButtonProps & { start: StartApi }) {
  const { request, start } = props;
  const {
    label = t('Start workout'),
    className = 'btn btn-primary',
    disabled = false,
    title,
    onStart,
  } = props;
  const running = useRunningWorkout();
  if (running && isSameTraining(request, running))
    return (
      <Link to={livePath(running.id)} className={className}>
        <Play size={15} aria-hidden /> {t('Continue workout')}
      </Link>
    );
  return (
    <button
      type="button"
      className={className}
      disabled={disabled || start.starting}
      title={title}
      onClick={() => {
        onStart?.();
        start.start(request);
      }}
    >
      <Play size={15} aria-hidden /> {label}
    </button>
  );
}

/** Starts a workout, or goes back into it when it is the one going on. Nothing for a coach. */
export function StartButton(props: StartButtonProps) {
  const start = useStart();
  return start && <Start {...props} start={start} />;
}
