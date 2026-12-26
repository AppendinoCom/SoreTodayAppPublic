import { Plus, RotateCcw, StickyNote, Trash2, X } from 'lucide-react';
import { useState } from 'react';
import type { LiveExercise } from '../../../api/types';
import { useEditOwnExercise } from '../../../catalog/useEditOwnExercise';
import { NoteList, useNoteDialogs } from '../../../notes/ExerciseNotes';
import { ConfirmDialog } from '../../../ui/ConfirmDialog';
import { Menu, type MenuItem } from '../../../ui/Menu';
import { Drawer } from '../../../ui/Overlay';
import type { SheetEdits } from './useSheetEdits';
import { t } from '../../../text/text';

interface MenuProps {
  exercise: LiveExercise;
  name: string;
  sheet: SheetEdits;
}

type Opened = 'notes' | 'reset' | 'remove' | null;

const loggedIn = ({ lines }: LiveExercise): number =>
  lines.filter((line) => line.logged !== null).length;

/** What can still be done with an exercise once the workout is finished, as in the app. */
export function sheetItems(
  { exercise, name, sheet }: MenuProps,
  open: (what: Exclude<Opened, null>) => void,
  /** What changes the exercise itself, for one of the lifter's own. */
  edit: readonly MenuItem[] = [],
): MenuItem[] {
  const logged = loggedIn(exercise);
  const isEnded = exercise.completed_at !== null;
  const skip: MenuItem = {
    ...{
      label: exercise.skipped ? t('Do it after all') : t('Skip exercise'),
      icon: <X size={14} />,
    },
    onSelect: () => sheet.skip(exercise, !exercise.skipped),
  };
  return [
    ...edit,
    { label: t('Notes'), icon: <StickyNote size={14} />, onSelect: () => open('notes') },
    ...(exercise.slot === null || isEnded ? [] : [skip]),
    {
      ...{ label: t('Reset'), icon: <RotateCcw size={14} />, ruled: true },
      disabled: logged === 0 && !exercise.skipped && !isEnded,
      onSelect: () => open('reset'),
    },
    {
      ...{ label: t('Remove from workout'), icon: <Trash2 size={14} />, danger: true },
      disabled: !exercise.removable,
      onSelect: () => (logged > 0 ? open('remove') : sheet.remove(exercise, name)),
    },
  ];
}

/** The lifter's notes on the exercise; one written here is of this workout. */
function SheetNotes({ exercise, name, sheet, onClose }: MenuProps & { onClose: () => void }) {
  const actions = sheet.notesOf(exercise);
  const { dialogs, write, askDelete } = useNoteDialogs(actions);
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
      <p className="text-[13px] text-mu">{name}</p>
      {exercise.notes.length === 0 ? (
        <p className="py-3 text-sm text-mu">{t('No notes on this exercise yet.')}</p>
      ) : (
        <NoteList notes={exercise.notes} actions={actions} onEdit={write} onDelete={askDelete} />
      )}
      {dialogs}
    </Drawer>
  );
}

/** The menu of an exercise of a finished workout and what it opens. */
export function SheetMenu(props: MenuProps) {
  const { exercise, name, sheet } = props;
  const [opened, setOpened] = useState<Opened>(null);
  const close = () => setOpened(null);
  const edit = useEditOwnExercise(exercise.exercise_id);
  return (
    <>
      <Menu
        label={t('Options of {name}', { name })}
        items={sheetItems(props, setOpened, edit.items)}
      />
      {edit.dialog}
      {opened === 'notes' && <SheetNotes {...props} onClose={close} />}
      <ConfirmDialog
        open={opened === 'reset'}
        title={t('Reset this exercise?')}
        body={t('Its logged sets in this workout will be removed.')}
        confirmLabel={t('Reset')}
        danger
        onConfirm={() => {
          sheet.reset(exercise);
          close();
        }}
        onCancel={close}
      />
      <ConfirmDialog
        open={opened === 'remove'}
        title={t('Remove {name}?', { name })}
        body={t(
          '{count, plural, one{{count} logged set will be discarded.} other{{count} logged sets will be discarded.}}',
          {
            count: loggedIn(exercise),
          },
        )}
        confirmLabel={t('Remove')}
        danger
        onConfirm={() => {
          sheet.remove(exercise, name);
          close();
        }}
        onCancel={close}
      />
    </>
  );
}
