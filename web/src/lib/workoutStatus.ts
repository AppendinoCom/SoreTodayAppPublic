import { t } from '../text/text';

/** How an unfinished workout reads: paused in the app, or simply not finished; null once done. */
export function unfinishedLabel(workout: {
  completed_at: string | null;
  paused_at?: string | null;
}): string | null {
  if (workout.completed_at) return null;
  return workout.paused_at ? t('Paused') : t('Not finished');
}

/** What the workout's pause button does: resume a paused one, pause one going on, none when done. */
export function pauseStep(workout: {
  completed_at: string | null;
  paused_at?: string | null;
}): 'pause' | 'resume' | null {
  if (workout.completed_at) return null;
  return workout.paused_at ? 'resume' : 'pause';
}
