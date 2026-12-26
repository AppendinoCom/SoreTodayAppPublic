import type { LiveWorkout } from '../../api/types';
import { Modal } from '../../ui/Overlay';
import { minutesLabel } from '../../lib/format';
import { progressText } from '../progress';
import { trainedSeconds } from '../useLiveWorkout';
import { hasWork } from './startRequest';
import { t } from '../../text/text';

/** Asked before another workout starts: one is still going on, here or on the phone. */
export function RunningQuestion({
  running,
  busy,
  onOpen,
  onEnd,
  onClose,
}: {
  running: LiveWorkout;
  busy: boolean;
  onOpen: () => void;
  onEnd: (how: 'finish' | 'discard') => void;
  onClose: () => void;
}) {
  const how = hasWork(running) ? 'finish' : 'discard';
  const time = minutesLabel(trainedSeconds(running, Date.now()));
  return (
    <Modal
      open
      title={t('A workout is in progress')}
      onClose={onClose}
      footer={
        <>
          <button
            type="button"
            className="btn btn-secondary"
            disabled={busy}
            onClick={() => onEnd(how)}
          >
            {how === 'finish' ? t('Finish it and start new') : t('Discard it and start new')}
          </button>
          <button type="button" className="btn btn-primary" disabled={busy} onClick={onOpen}>
            {t('Continue workout')}
          </button>
        </>
      }
    >
      <p className="text-sm font-medium">{running.name ?? t('Workout')}</p>
      <p className="mt-0.5 text-sm text-mu">
        {[progressText(running), time].filter(Boolean).join(' · ')}
      </p>
    </Modal>
  );
}
