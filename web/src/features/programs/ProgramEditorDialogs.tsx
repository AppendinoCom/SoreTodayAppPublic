import type { ProgramDocument } from '../../editor/model';
import type { WeekChange } from '../../editor/program';
import { ConfirmDialog } from '../../ui/ConfirmDialog';
import type { Trained } from '../../editor/trained';
import { WeekSettingsDialog } from '../../editor/WeekSettingsDialog';
import { t } from '../../text/text';

export interface WeekDialogState {
  program: ProgramDocument;
  weekNumber: number;
  trained: Trained;
  onClose: () => void;
  onSave: (change: WeekChange) => void;
  onDuplicate: () => void;
  onRemove: () => void;
  onFlatten: () => void;
}

export function WeekDialog({ state }: { state: WeekDialogState | null }) {
  if (!state) return null;
  return <WeekSettingsDialog {...state} />;
}

export function ConfirmDialogs({
  deleteDay,
  onCancelDeleteDay,
  onConfirmDeleteDay,
  leaveOpen,
  onCancelLeave,
  onConfirmLeave,
}: {
  deleteDay: { id: string; name: string } | null;
  onCancelDeleteDay: () => void;
  onConfirmDeleteDay: () => void;
  leaveOpen: boolean;
  onCancelLeave: () => void;
  onConfirmLeave: () => void;
}) {
  return (
    <>
      <ConfirmDialog
        open={deleteDay !== null}
        title={t('Delete day?')}
        body={t('“{name}” and its week overrides will be removed from the program.', {
          name: deleteDay?.name ?? t('This day'),
        })}
        confirmLabel={t('Delete day')}
        danger
        onCancel={onCancelDeleteDay}
        onConfirm={onConfirmDeleteDay}
      />
      <ConfirmDialog
        open={leaveOpen}
        title={t('Leave without saving?')}
        body={t(
          'The changes stay in this browser. The editor offers them when you open the program again.',
        )}
        confirmLabel={t('Leave')}
        onCancel={onCancelLeave}
        onConfirm={onConfirmLeave}
      />
    </>
  );
}
