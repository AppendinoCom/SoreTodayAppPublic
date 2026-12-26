import type { LiveWorkout } from '../../api/types';
import { blocksOf } from '../../live/progress';
import { Modal } from '../../ui/Overlay';
import { t } from '../../text/text';

interface FinishDialogProps {
  workout: LiveWorkout;
  /** Sets filled in and not ticked. */
  entered: number;
  /** A cardio session is still running. */
  runs: boolean;
  busy: boolean;
  onFinish: (tickEntered: boolean) => void;
  onDiscard: () => void;
  onClose: () => void;
}

function Left({ workout, entered, runs }: Pick<FinishDialogProps, 'workout' | 'entered' | 'runs'>) {
  const blocks = blocksOf(workout.exercises);
  const left = workout.total_sets - workout.done_sets;
  const done =
    workout.done_sets === 0
      ? t('No set is logged.')
      : t('{count, plural, one{{count} set done.} other{{count} sets done.}}', {
          count: workout.done_sets,
        });
  return (
    <div className="space-y-1 text-sm text-mu">
      <p>
        {(workout.total_sets > 0 || !blocks) && done}{' '}
        {left > 0 &&
          t('{count, plural, one{{count} set left undone.} other{{count} sets left undone.}}', {
            count: left,
          })}{' '}
        {blocks && t('{done} of {total} blocks done.', { done: blocks.done, total: blocks.total })}
      </p>
      {runs && (
        <p className="text-tx">{t('The cardio still running ends now, with the time it took.')}</p>
      )}
      {entered > 0 && (
        <p className="text-tx">
          {t(
            '{count, plural, one{{count} set is filled in but not ticked.} other{{count} sets are filled in but not ticked.}}',
            { count: entered },
          )}
        </p>
      )}
    </div>
  );
}

/** Asked before a workout with sets left is finished. */
export function FinishDialog(props: FinishDialogProps) {
  const { workout, entered, runs, busy, onFinish, onDiscard, onClose } = props;
  const isEmpty =
    entered === 0 &&
    !runs &&
    workout.exercises.every((exercise) => exercise.lines.every((line) => line.logged === null));
  const button = (label: string, primary: boolean, onClick: () => void) => (
    <button
      type="button"
      className={primary ? 'btn btn-primary' : 'btn btn-secondary'}
      disabled={busy}
      onClick={onClick}
    >
      {label}
    </button>
  );
  return (
    <Modal
      open
      title={t('Finish workout?')}
      onClose={onClose}
      footer={
        <>
          {button(t('Keep training'), false, onClose)}
          {isEmpty && button(t('Discard workout'), false, onDiscard)}
          {entered > 0 &&
            button(
              t('{count, plural, one{Finish without it} other{Finish without them}}', {
                count: entered,
              }),
              false,
              () => onFinish(false),
            )}
          {button(
            entered > 0
              ? t(
                  '{count, plural, one{Tick {count} set and finish} other{Tick {count} sets and finish}}',
                  {
                    count: entered,
                  },
                )
              : t('Finish workout'),
            true,
            () => onFinish(entered > 0),
          )}
        </>
      }
    >
      <Left {...{ workout, entered, runs }} />
    </Modal>
  );
}
