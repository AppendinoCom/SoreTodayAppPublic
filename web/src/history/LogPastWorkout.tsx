import type { ReactNode } from 'react';
import { useNavigate } from 'react-router-dom';
import { CardioLogFields } from '../cardio/CardioLogFields';
import { workoutPath } from '../stats/opens';
import { Modal } from '../ui/Overlay';
import { Segmented } from '../ui/Segmented';
import { useOpenFromAddress } from '../ui/useOpenFromAddress';
import { PastWorkoutFields } from './PastWorkoutFields';
import type { PastOpening } from './pastForms';
import { useLogPast } from './useLogPast';
import { t } from '../text/text';

/** The history page with this open: what the command palette's action leads to. */
export const LOG_PAST_PATH = '/progress?view=history&log=1';

/** Home with it open for an activity of today, where Progress is hidden. */
export const LOG_ACTIVITY_PATH = '/?log=1';

const KINDS = [
  { value: 'lifting', label: t('Lifting') },
  { value: 'cardio', label: t('Cardio') },
] as const;

const TITLE = { 'past-workout': t('Log a past workout'), activity: t('Log an activity') } as const;

/**
 * Logging a workout done earlier, of lifting or of cardio, which then opens. An activity logged
 * among those of today stays in their list; lifting opens still, for its sets.
 */
export function useLogPastDialog(opening: PastOpening = 'past-workout'): {
  open: () => void;
  dialog: ReactNode;
} {
  const navigate = useNavigate();
  const log = useLogPast(opening, (id, kind) => {
    if (opening === 'past-workout' || kind === 'lifting') void navigate(workoutPath(id));
  });
  useOpenFromAddress('log', log.open);
  const { forms } = log;
  const cardio = forms?.kind === 'cardio';
  return {
    open: log.open,
    dialog: (
      <Modal
        open={forms !== null}
        title={TITLE[opening]}
        subtitle={cardio ? undefined : t('It opens next, to add what you did.')}
        onClose={log.close}
        footer={
          <>
            <button type="button" className="btn btn-ghost" onClick={log.close}>
              {t('Cancel')}
            </button>
            <button
              type="button"
              className="btn btn-primary"
              disabled={log.saving}
              onClick={log.submit}
            >
              {log.saving ? t('Logging…') : cardio ? t('Log session') : t('Log workout')}
            </button>
          </>
        }
      >
        {forms && (
          <div className="space-y-4">
            <Segmented options={KINDS} value={forms.kind} onChange={log.setKind} />
            {cardio ? (
              <CardioLogFields
                form={forms.cardio}
                activities={log.activities}
                onChange={log.setCardio}
              />
            ) : (
              <PastWorkoutFields form={forms.lifting} onChange={log.setLifting} />
            )}
            {log.error && <p className="text-sm text-rd">{log.error}</p>}
          </div>
        )}
      </Modal>
    ),
  };
}

/** The button for it, where it is one of the page's actions. */
export function LogPastWorkout() {
  const { open, dialog } = useLogPastDialog();
  return (
    <>
      <button type="button" className="btn btn-secondary" onClick={open}>
        {t('Log a past workout')}
      </button>
      {dialog}
    </>
  );
}
