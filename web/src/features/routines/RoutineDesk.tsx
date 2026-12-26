import type { RoutineFolder } from '../../api/types';
import { Desk } from '../../editor/desk/Desk';
import { programOfRoutine, routineOfProgram } from '../../editor/desk/deskDocument';
import { EditorBar } from '../../editor/desk/EditorBar';
import { DeskProvider, useDeskState } from '../../editor/desk/useDesk';
import { EffortField } from '../../editor/EffortField';
import { KeptDraftLine } from '../../editor/KeptDraftLine';
import { setRoutineEffort } from '../../editor/routine';
import type { DraftHistory } from '../../editor/useDraftHistory';
import type { KeptDraft } from '../../editor/useKeptDraft';
import { StartButton } from '../../live/start/StartButton';
import { CheckSwitch, PlanOrCheck, useCheckView } from '../../planCheck/DraftCheck';
import { DraftBrief } from '../../planCheck/PlanCheckBrief';
import { useTwoColumns } from '../../ui/useDesktop';
import type { RoutineDraft } from './useRoutineEditor';
import { t } from '../../text/text';

/** The folder the routine is filed in; saved with the routine, taken back with Undo. */
function FolderField({
  value,
  folders,
  onFolder,
}: {
  value: string | null;
  folders: readonly RoutineFolder[];
  onFolder: (id: string | null) => void;
}) {
  if (folders.length === 0) return null;
  return (
    <>
      <h3 className="desk-label">{t('Folder')}</h3>
      <select
        className="cell-field cell-field-boxed cell-select"
        aria-label={t('Folder')}
        value={value ?? ''}
        onChange={(event) => onFolder(event.target.value || null)}
      >
        <option value="">{t('No folder')}</option>
        {folders.map((folder) => (
          <option key={folder.id} value={folder.id}>
            {folder.name}
          </option>
        ))}
      </select>
    </>
  );
}

/** A workout is started from the routine as it is saved. */
const StartSaved = ({ routineId, dirty }: { routineId: string; dirty: boolean }) => (
  <StartButton
    request={{ from: 'routine', routineId }}
    className="btn btn-secondary"
    disabled={dirty}
    title={dirty ? t('Save the routine first') : undefined}
  />
);

/** What is a routine's own, over the fields it shares with the day of a program. */
function AboutRoutine({
  draft,
  history,
  folders,
}: {
  draft: RoutineDraft;
  history: DraftHistory<RoutineDraft>;
  folders: readonly RoutineFolder[];
}) {
  const { routine } = draft;
  return (
    <>
      <FolderField
        value={draft.folderId}
        folders={folders}
        onFolder={(folderId) => history.edit({ ...draft, folderId }, t('change the folder'))}
      />
      <h3 className="desk-label">{t('Effort tracking')}</h3>
      <EffortField
        value={routine.effort}
        className="cell-field cell-field-boxed"
        onPick={(effort) =>
          history.edit(
            { ...draft, routine: setRoutineEffort(routine, effort) },
            t('change effort tracking'),
          )
        }
      />
    </>
  );
}

interface RoutineDeskProps {
  draft: RoutineDraft;
  history: DraftHistory<RoutineDraft>;
  kept: KeptDraft<RoutineDraft>;
  folders: readonly RoutineFolder[];
  /** The exercise the page was asked to open. */
  slotId: string | null;
  /** The routine is on the server already; a new one is not. */
  saved: boolean;
  saving: boolean;
  onBack: () => void;
  onSave: () => void;
}

/** The routine editor on a computer: the same desk as a program's, without weeks and days. */
export function RoutineDesk(props: RoutineDeskProps) {
  const { draft, history, kept, folders, slotId, saved, saving, onBack, onSave } = props;
  const { routine } = draft;
  const desk = useDeskState({
    kind: 'routine',
    program: programOfRoutine(routine),
    edit: (next, label, key) =>
      history.edit({ ...draft, routine: routineOfProgram(next) }, label, key),
    running: false,
    week: 1,
    dayId: routine.id,
    slotId,
    onOpen: () => undefined,
  });
  const view = useCheckView();
  const isWide = useTwoColumns();
  return (
    <DeskProvider value={desk}>
      <EditorBar
        title={routine.name.trim() || t('Untitled routine')}
        backLabel={t('Routines')}
        history={history}
        saving={saving}
        canSave={history.dirty && routine.name.trim() !== ''}
        onBack={onBack}
        onSave={onSave}
      >
        {/* An open check needs the room for the way back. */}
        {saved && (isWide || !view.isOpen) && (
          <StartSaved routineId={routine.id} dirty={history.dirty} />
        )}
        <CheckSwitch view={view} isShort={!isWide} />
      </EditorBar>
      <PlanOrCheck
        {...{ view, draft: { routine }, isDesk: true }}
        onPlace={(place) => desk.select(place.slotId)}
      >
        <Desk
          notice={<KeptDraftLine kept={kept} />}
          plan={null}
          aboutDay={
            <>
              <DraftBrief draft={{ routine }} isDesk onOpen={() => view.show(true)} />
              <AboutRoutine {...{ draft, history, folders }} />
            </>
          }
        />
      </PlanOrCheck>
    </DeskProvider>
  );
}
