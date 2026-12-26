import { Link } from 'react-router-dom';
import type { LiveWorkout } from '../api/types';
import { formatClock } from '../lib/format';
import { cn } from '../ui/cn';
import { Status } from '../ui/Status';
import { useLive } from './liveContext';
import { progressText } from './progress';
import { useRestLeft } from './rest/useRest';
import { workoutTitle } from './standing';
import { livePath } from './types';
import { useTrainedSeconds } from './useLiveWorkout';
import { t, tc } from '../text/text';

/** What is left of the rest, in the band; nothing between rests. */
function RestLeft({ workoutId }: { workoutId: string }) {
  const { timer, left } = useRestLeft(useLive().rest);
  if (timer?.workoutId !== workoutId) return null;
  return (
    <span className="shrink-0 tabular-nums text-acd">
      {tc('pause', 'Rest')} <span className="font-semibold">{formatClock(left)}</span>
    </span>
  );
}

/**
 * The workout going on, on every page: its name, its time and a way back into it. Over the tab
 * bar on the phone, at the foot of the page on the desktop.
 */
export function RunningBand({ workout }: { workout: LiveWorkout }) {
  const seconds = useTrainedSeconds(workout);
  const paused = workout.paused_at !== null;
  return (
    <Link
      to={livePath(workout.id)}
      data-testid="running-band"
      aria-label={t('Open the workout in progress: {name}', {
        name: workoutTitle(workout),
      })}
      className={cn(
        'glass fixed inset-x-3 bottom-[76px] z-30 mx-auto flex max-w-md items-center gap-3 rounded-[18px] px-4 py-2.5 text-sm',
        'lg:sticky lg:inset-x-auto lg:bottom-0 lg:mx-0 lg:max-w-none lg:rounded-none lg:border-0 lg:border-t lg:border-line lg:bg-page lg:px-8 lg:py-2.5 lg:text-[13px] lg:shadow-none lg:backdrop-blur-none lg:hover:bg-hover',
      )}
    >
      <Status tone={paused ? 'warn' : 'ac'} className="shrink-0">
        <span className="sr-only lg:not-sr-only">{paused ? t('Paused') : t('In progress')}</span>
      </Status>
      <span className="min-w-0 truncate font-semibold">{workoutTitle(workout)}</span>
      <span className="shrink-0 tabular-nums text-mu">{formatClock(seconds)}</span>
      <span className="hidden shrink-0 tabular-nums text-mu sm:inline">
        {progressText(workout)}
      </span>
      <RestLeft workoutId={workout.id} />
      <span className="ml-auto shrink-0 font-semibold text-acd">
        {paused ? t('Resume') : t('Open')}
      </span>
    </Link>
  );
}
