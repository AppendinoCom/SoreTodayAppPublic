import { Plus } from 'lucide-react';
import type { LiveExercise } from '../../../api/types';
import { NoteList, useNoteDialogs } from '../../../notes/ExerciseNotes';
import { Drawer } from '../../../ui/Overlay';
import { useLivePage } from '../livePageContext';
import { t } from '../../../text/text';

/** The lifter's notes on an exercise, beside the workout. */
export function NotesDrawer({
  exercise,
  onClose,
}: {
  exercise: LiveExercise;
  onClose: () => void;
}) {
  const { workout, training } = useLivePage();
  const now = workout.exercises.find((each) => each.key === exercise.key) ?? exercise;
  const { dialogs, write, askDelete } = useNoteDialogs({
    save: (text, id) => training.saveNote(now, text, id),
    remove: (id) => training.deleteNote(now, id),
  });
  return (
    <Drawer
      open
      title={t('Notes')}
      onClose={onClose}
      footer={
        <button type="button" className="btn btn-secondary" onClick={() => write(null)}>
          <Plus size={15} aria-hidden /> {t('Add note')}
        </button>
      }
    >
      <p className="text-[13px] text-mu">{now.name}</p>
      {now.notes.length === 0 ? (
        <p className="py-3 text-sm text-mu">{t('No notes on this exercise yet.')}</p>
      ) : (
        <NoteList
          notes={now.notes}
          actions={{ order: (ids) => training.orderNotes(now, ids) }}
          onEdit={write}
          onDelete={askDelete}
        />
      )}
      {dialogs}
    </Drawer>
  );
}
