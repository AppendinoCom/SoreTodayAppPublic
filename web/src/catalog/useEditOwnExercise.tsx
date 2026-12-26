import { Pencil } from 'lucide-react';
import { useState, type ReactNode } from 'react';
import type { MenuItem } from '../ui/Menu';
import { ownExerciseForm } from './ownExercise';
import { OwnExerciseDialog } from './OwnExerciseDialog';
import { useExerciseCatalog } from './useExerciseCatalog';
import { t } from '../text/text';

/**
 * "Edit exercise" for the menu of an exercise in a workout, and the form it opens. Only one of the
 * lifter's own has it; the change is to the exercise, so it shows everywhere.
 */
export function useEditOwnExercise(id: string): { items: MenuItem[]; dialog: ReactNode } {
  const [open, setOpen] = useState(false);
  const known = useExerciseCatalog().byId.get(id);
  if (known?.source !== 'own') return { items: [], dialog: null };
  const close = () => setOpen(false);
  return {
    items: [
      { label: t('Edit exercise'), icon: <Pencil size={14} />, onSelect: () => setOpen(true) },
    ],
    dialog: open && (
      <OwnExerciseDialog
        initial={ownExerciseForm(known)}
        exerciseId={id}
        onClose={close}
        onSaved={close}
      />
    ),
  };
}
