import { useState } from 'react';
import type { LiveExercise } from '../../../api/types';
import { doneSession, doneSessionText } from '../../../live/cardio/doneSession';
import { resultForm } from '../../../live/cardio/resultForm';
import { isClosed } from '../../../live/types';
import { Status } from '../../../ui/Status';
import { useLivePage } from '../livePageContext';
import { Segments, SegmentsToggle } from './Segments';
import { SessionDialog } from './SessionDialog';
import { useActivity } from './useActivity';
import { t } from '../../../text/text';

/** A session that is done, in one line; its result can be corrected, and its parts looked at. */
export function SessionDone({ exercise }: { exercise: LiveExercise }) {
  const { training, cardio, units } = useLivePage();
  const activity = useActivity(exercise);
  const [asks, setAsks] = useState(false);
  const [shows, setShows] = useState(false);
  const done = doneSession(exercise);
  if (done === null) return null;
  return (
    <div className="pb-3">
      <div className="flex min-h-10 flex-wrap items-center gap-x-3 gap-y-1 text-sm lg:text-[13px]">
        <Status tone="ok">{t('Completed')}</Status>
        <span className="tabular-nums">{doneSessionText(done, activity, units.distance)}</span>
        <button type="button" className="link" onClick={() => setAsks(true)}>
          {t('Edit')}
        </button>
        <SegmentsToggle {...{ exercise, shows }} onToggle={() => setShows(!shows)} />
        {isClosed(exercise) && (
          <button type="button" className="link" onClick={() => training.reopen(exercise)}>
            {t('Reopen exercise')}
          </button>
        )}
      </div>
      {shows && <Segments exercise={exercise} />}
      {asks && (
        <SessionDialog
          title={t('Result · {name}', { name: exercise.name ?? t('Session') })}
          activity={activity}
          initial={resultForm(done, done.details, activity, units.distance)}
          onSave={(result) => cardio.correct(exercise, result)}
          onClose={() => setAsks(false)}
        />
      )}
    </div>
  );
}
