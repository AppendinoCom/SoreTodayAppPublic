import { Play } from 'lucide-react';
import { useState } from 'react';
import { useStart } from '../live/start/startContext';
import type { StartRequest } from '../live/start/startRequest';
import { ConfirmDialog } from '../ui/ConfirmDialog';
import type { Waiting } from './runWaits';
import { useRunWrites } from './useRunWrites';
import { t } from '../text/text';

/** Goes on with a paused program, or begins one meant for a later day today. */
export function ResumeButton({ programId, startsOn }: Waiting) {
  const { pause } = useRunWrites();
  return (
    <button
      type="button"
      className="btn btn-primary"
      disabled={pause.isPending}
      onClick={() => pause.mutate({ programId, paused: false })}
    >
      <Play size={15} aria-hidden /> {startsOn === null ? t('Resume program') : t('Start now')}
    </button>
  );
}

/** Starts a day of a program that waits: asked first, as it sets the program going again. */
export function ResumeAndStart({
  programId,
  startsOn,
  request,
}: Waiting & { request: StartRequest }) {
  const start = useStart();
  const { pause } = useRunWrites();
  const [isAsked, setAsked] = useState(false);
  if (start === null) return null;
  const isPaused = startsOn === null;
  // The button is gone once the program goes on, so the workout does not wait for it.
  const goOn = () =>
    void pause.mutateAsync({ programId, paused: false }).then(
      () => start.start(request),
      () => setAsked(false),
    );
  return (
    <>
      <button
        type="button"
        className="btn btn-secondary btn-sm"
        disabled={start.starting}
        onClick={() => setAsked(true)}
      >
        <Play size={15} aria-hidden /> {t('Start')}
      </button>
      <ConfirmDialog
        open={isAsked}
        title={isPaused ? t('The program is paused') : t('The program has not started yet')}
        body={
          isPaused
            ? t('Starting this workout resumes the program.')
            : t('Starting this workout begins the program today.')
        }
        confirmLabel={isPaused ? t('Resume and start') : t('Start now')}
        busy={pause.isPending}
        onConfirm={goOn}
        onCancel={() => setAsked(false)}
      />
    </>
  );
}
