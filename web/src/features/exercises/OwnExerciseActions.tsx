import { useMutation, useQueryClient } from '@tanstack/react-query';
import { Pencil } from 'lucide-react';
import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import type { CatalogExercise, Exercise } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { ownExerciseForm } from '../../catalog/ownExercise';
import { OwnExerciseDialog } from '../../catalog/OwnExerciseDialog';
import { ConfirmDialog } from '../../ui/ConfirmDialog';
import { useNotice } from '../../ui/Notice';
import { t } from '../../text/text';

/** Changes an exercise of the lifter's own. */
export function EditOwnExercise({ exercise }: { exercise: CatalogExercise }) {
  const [open, setOpen] = useState(false);
  return (
    <>
      <button type="button" className="btn btn-secondary" onClick={() => setOpen(true)}>
        <Pencil size={16} /> {t('Edit')}
      </button>
      {open && (
        <OwnExerciseDialog
          initial={ownExerciseForm(exercise)}
          exerciseId={exercise.id}
          onClose={() => setOpen(false)}
          onSaved={() => setOpen(false)}
        />
      )}
    </>
  );
}

/** Takes an exercise of the lifter's own out of the lists; its history stays. */
export function ArchiveDialog({
  exercise,
  onClose,
}: {
  exercise: CatalogExercise;
  onClose: () => void;
}) {
  const { api } = useAuth();
  const navigate = useNavigate();
  const notice = useNotice();
  const queryClient = useQueryClient();
  const archive = useMutation({
    mutationFn: () =>
      api.patch<Exercise>(`/v1/exercises/${encodeURIComponent(exercise.id)}`, {
        is_archived: true,
      }),
    onSuccess: async () => {
      notice.show(t('Exercise archived'));
      await queryClient.invalidateQueries({ queryKey: ['exercise-catalog'] });
      navigate('/progress?view=exercises');
    },
    onError: (error) => notice.error(error),
  });
  return (
    <ConfirmDialog
      open
      title={t('Archive exercise?')}
      body={t('“{name}” leaves your library and pickers. Workouts that have it keep it.', {
        name: exercise.name,
      })}
      confirmLabel={t('Archive')}
      busy={archive.isPending}
      onCancel={onClose}
      onConfirm={() => archive.mutate()}
    />
  );
}
