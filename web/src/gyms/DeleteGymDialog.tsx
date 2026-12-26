import type { Gym } from '../api/types';
import { ConfirmDialog } from '../ui/ConfirmDialog';
import type { useGymWrites } from './useGyms';
import { t } from '../text/text';

export function DeleteGymDialog({
  gym,
  remove,
  onClose,
  onDeleted = onClose,
}: {
  /** The gym asked about; null while none is. */
  gym: Gym | null;
  remove: ReturnType<typeof useGymWrites>['remove'];
  onClose: () => void;
  onDeleted?: () => void;
}) {
  return (
    <ConfirmDialog
      open={gym !== null}
      title={t('Delete {name}?', { name: gym?.name ?? '' })}
      body={t('Your workouts stay. Only the gym and its equipment list go.')}
      confirmLabel={t('Delete')}
      danger
      busy={remove.isPending}
      onCancel={onClose}
      onConfirm={() => gym && remove.mutate(gym.id, { onSuccess: onDeleted })}
    />
  );
}
