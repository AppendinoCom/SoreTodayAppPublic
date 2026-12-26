import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import type { LiveWorkout } from '../../api/types';
import { useLive } from '../../live/liveContext';
import { useTrainingChanged } from '../../live/start/useTrainingChanged';
import { useRunningWorkout } from '../../live/useLiveWorkout';
import { useWorkoutEnd } from '../../live/useWorkoutEnd';
import { workoutPath } from '../../stats/opens';
import { ConfirmDialog } from '../../ui/ConfirmDialog';
import { useNotice } from '../../ui/Notice';
import { SectionCard } from '../../ui/States';
import { t } from '../../text/text';

function OpenWorkout({ workout: { id, name } }: { workout: LiveWorkout }) {
  const { clocks } = useLive();
  const end = useWorkoutEnd();
  const changed = useTrainingChanged();
  const navigate = useNavigate();
  const notice = useNotice();
  const [isAsked, setAsked] = useState(false);
  const [busy, setBusy] = useState(false);
  const finish = async () => {
    setBusy(true);
    try {
      await end.finish(id);
      clocks.forget(id);
      changed();
      void navigate(workoutPath(id), { state: { finished: true } });
    } catch (error) {
      notice.error(error);
      setBusy(false);
    }
  };
  return (
    <SectionCard
      title={t('A workout is still open')}
      actions={
        <button type="button" className="btn btn-primary btn-sm" onClick={() => setAsked(true)}>
          {t('End workout')}
        </button>
      }
    >
      <p className="text-sm text-mu">
        {t(
          '{name} is in progress. End it to save it to your history; workouts stay hidden in Wellness focus.',
          { name: name ?? t('Free workout') },
        )}
      </p>
      <ConfirmDialog
        open={isAsked}
        title={t('End this workout?')}
        body={t('What you logged is kept. You can still edit it afterwards.')}
        confirmLabel={t('End workout')}
        busy={busy}
        onConfirm={() => void finish()}
        onCancel={() => setAsked(false)}
      />
    </SectionCard>
  );
}

/**
 * A workout left open while the portal is in Wellness focus (it came from the phone, or began
 * before): its page is hidden there, so it is ended from Home.
 */
export function OpenWorkoutToday() {
  const workout = useRunningWorkout();
  return workout && <OpenWorkout workout={workout} />;
}
