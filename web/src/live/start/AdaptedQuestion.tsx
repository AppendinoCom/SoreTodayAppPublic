import type { AdaptedDay } from '../../api/types';
import { adaptedText } from '../../smart/adaptedDay';
import { AdaptedSwaps } from '../../smart/AdaptedSwaps';
import { Modal } from '../../ui/Overlay';
import { t } from '../../text/text';

/** Asked before a program day starts in a gym that cannot do all of it. */
export function AdaptedQuestion({
  day,
  busy,
  onAnswer,
  onClose,
}: {
  day: AdaptedDay;
  busy: boolean;
  onAnswer: (how: 'adapted' | 'planned') => void;
  onClose: () => void;
}) {
  return (
    <Modal
      open
      title={t('{dayName}, adapted to this gym', { dayName: day.day_name ?? day.program_name })}
      onClose={onClose}
      footer={
        <>
          <button
            type="button"
            className="btn btn-secondary"
            disabled={busy}
            onClick={() => onAnswer('planned')}
          >
            {t('Start as planned')}
          </button>
          <button
            type="button"
            className="btn btn-primary"
            disabled={busy}
            onClick={() => onAnswer('adapted')}
          >
            {t('Start adapted day')}
          </button>
        </>
      }
    >
      <p className="mb-3 text-sm text-mu">
        {adaptedText(day)}{' '}
        {!day.is_paused && t('Only for this workout; the program stays as it is.')}
      </p>
      <AdaptedSwaps day={day} />
    </Modal>
  );
}
