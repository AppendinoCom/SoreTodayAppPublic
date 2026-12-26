import { useState } from 'react';
import type { Routine, RoutineFolder } from '../../api/types';
import { AskDialog } from '../../ui/AskDialog';
import { CheckLabel } from '../../ui/CheckLabel';
import { ConfirmDialog } from '../../ui/ConfirmDialog';
import { SelectField, TextField } from '../../ui/Fields';
import type { RoutinesPageState } from './useRoutinesPage';
import { routineText } from '../../text/planTexts';
import { t } from '../../text/text';

function FolderNameDialog({
  folder,
  busy,
  onSave,
  onClose,
}: {
  /** The folder to rename; left out for a new one. */
  folder?: RoutineFolder | undefined;
  busy: boolean;
  onSave: (name: string) => void;
  onClose: () => void;
}) {
  const [name, setName] = useState(folder?.name ?? '');
  const typed = name.trim();
  return (
    <AskDialog
      title={folder ? t('Rename folder') : t('New folder')}
      confirm={folder ? t('Rename') : t('Create folder')}
      ready={typed !== '' && typed !== folder?.name && !busy}
      onConfirm={() => onSave(typed)}
      onClose={onClose}
    >
      <FolderNameField name={name} onName={setName} />
    </AskDialog>
  );
}

const NEW_FOLDER = 'new';
/** The app's limit for the name of a folder. */
const NAME_LENGTH = 60;

function FolderNameField({ name, onName }: { name: string; onName: (name: string) => void }) {
  return (
    <TextField
      label={t('Folder name')}
      autoFocus
      maxLength={NAME_LENGTH}
      placeholder={t('e.g. Push / Pull')}
      value={name}
      onChange={(event) => onName(event.target.value)}
    />
  );
}

function MoveDialog({
  routine,
  folders,
  busy,
  onMove,
  onMoveToNew,
  onClose,
}: {
  routine: Routine;
  folders: RoutineFolder[];
  busy: boolean;
  onMove: (folderId: string | null) => void;
  onMoveToNew: (name: string) => void;
  onClose: () => void;
}) {
  const now = folders.some((folder) => folder.id === routine.folder_id)
    ? `at ${routine.folder_id}`
    : '';
  const [picked, setPicked] = useState(folders.length === 0 ? NEW_FOLDER : now);
  const [name, setName] = useState('');
  const isNew = picked === NEW_FOLDER;
  const isReady = isNew ? name.trim() !== '' : picked !== now;
  return (
    <AskDialog
      title={t('Move {name}', { name: routineText(routine.name) })}
      confirm={t('Move')}
      ready={isReady && !busy}
      onConfirm={() =>
        isNew ? onMoveToNew(name.trim()) : onMove(picked === '' ? null : picked.slice(3))
      }
      onClose={onClose}
    >
      <div className="space-y-4">
        <SelectField
          label={t('Folder')}
          autoFocus={!isNew}
          options={[
            { value: '', label: t('No folder') },
            ...folders.map((folder) => ({
              value: `at ${folder.id}`,
              label: folder.name,
            })),
            { value: NEW_FOLDER, label: t('New folder') },
          ]}
          value={picked}
          onChange={(event) => setPicked(event.target.value)}
        />
        {isNew && <FolderNameField name={name} onName={setName} />}
      </div>
    </AskDialog>
  );
}

/** Which routines a link or a file is made of: all of them ticked at first, as in the app. */
function ChooseRoutinesDialog({
  routines,
  folders,
  to,
  onChosen,
  onClose,
}: {
  routines: Routine[];
  folders: RoutineFolder[];
  to: 'share' | 'export';
  onChosen: (routines: Routine[]) => void;
  onClose: () => void;
}) {
  const [left, setLeft] = useState<ReadonlySet<string>>(new Set());
  const chosen = routines.filter(({ id }) => !left.has(id));
  const toggle = (id: string) => {
    const next = new Set(left);
    if (!next.delete(id)) next.add(id);
    setLeft(next);
  };
  const folderOf = ({ folder_id }: Routine) => folders.find(({ id }) => id === folder_id)?.name;
  const count = chosen.length;
  return (
    <AskDialog
      title={t('Which routines?')}
      confirm={
        to === 'share'
          ? t('{count, plural, one{Link {count} routine} other{Link {count} routines}}', { count })
          : t('{count, plural, one{Export {count} routine} other{Export {count} routines}}', {
              count,
            })
      }
      ready={count > 0}
      onConfirm={() => onChosen(chosen)}
      onClose={onClose}
    >
      {routines.map((routine) => (
        <CheckLabel
          key={routine.id}
          checked={!left.has(routine.id)}
          onChange={() => toggle(routine.id)}
        >
          <span className="min-w-0 flex-1 truncate">{routineText(routine.name)}</span>
          <span className="max-w-[40%] truncate text-secondary text-mu">{folderOf(routine)}</span>
        </CheckLabel>
      ))}
    </AskDialog>
  );
}

function DeleteDialog({
  dialog,
  busy,
  actions,
  onClose,
}: {
  dialog: RoutinesPageState['dialog'];
  busy: boolean;
  actions: RoutinesPageState['actions'];
  onClose: () => void;
}) {
  const routine = dialog?.kind === 'deleteRoutine' ? dialog.routine : null;
  const folder = dialog?.kind === 'deleteFolder' ? dialog.folder : null;
  return (
    <>
      <ConfirmDialog
        open={routine !== null}
        title={t('Delete routine?')}
        body={t(
          '“{name}” will be deleted on every device. Workouts started from it keep their own copy of the plan.',
          { name: routineText(routine?.name ?? '') },
        )}
        confirmLabel={t('Delete routine')}
        danger
        busy={busy}
        onCancel={onClose}
        onConfirm={() => routine && actions.remove(routine)}
      />
      <ConfirmDialog
        open={folder !== null}
        title={t('Delete {name}?', { name: folder?.name ?? '' })}
        body={t('The folder goes; its routines stay, outside any folder.')}
        confirmLabel={t('Delete folder')}
        danger
        busy={busy}
        onCancel={onClose}
        onConfirm={() => folder && actions.removeFolder(folder)}
      />
    </>
  );
}

export function RoutinesDialogs({
  page,
  routines,
  folders,
  onChosen,
}: {
  page: RoutinesPageState;
  routines: Routine[];
  folders: RoutineFolder[];
  /** The routines picked for one link or one file. */
  onChosen: (routines: Routine[], to: 'share' | 'export') => void;
}) {
  const { dialog, setDialog, actions, busy } = page;
  const onClose = () => setDialog(null);
  return (
    <>
      {dialog?.kind === 'newFolder' && (
        <FolderNameDialog busy={busy} onSave={actions.createFolder} onClose={onClose} />
      )}
      {dialog?.kind === 'renameFolder' && (
        <FolderNameDialog
          folder={dialog.folder}
          busy={busy}
          onSave={(name) => actions.renameFolder(dialog.folder, name)}
          onClose={onClose}
        />
      )}
      {dialog?.kind === 'moveRoutine' && (
        <MoveDialog
          routine={dialog.routine}
          folders={folders}
          busy={busy}
          onMove={(folderId) => actions.move(dialog.routine, folderId)}
          onMoveToNew={(name) => actions.moveToNew(dialog.routine, name)}
          onClose={onClose}
        />
      )}
      {dialog?.kind === 'choose' && (
        <ChooseRoutinesDialog
          {...{ routines, folders, onClose }}
          to={dialog.to}
          onChosen={(chosen) => {
            onClose();
            onChosen(chosen, dialog.to);
          }}
        />
      )}
      <DeleteDialog dialog={dialog} busy={busy} actions={actions} onClose={onClose} />
    </>
  );
}
