import { CalendarDays } from 'lucide-react';
import { useState } from 'react';
import { Desk } from '../../editor/desk/Desk';
import { planActions } from '../../editor/desk/deskActions';
import { EditorBar } from '../../editor/desk/EditorBar';
import {
  ProgramSettingsDialog,
  ScheduleDialog,
  TechniquesDialog,
} from '../../editor/desk/ProgramDialogs';
import { DeskProvider, useDesk, useDeskState } from '../../editor/desk/useDesk';
import { WeekTree } from '../../editor/desk/WeekTree';
import { KeptDraftLine } from '../../editor/KeptDraftLine';
import type { ProgramDocument } from '../../editor/model';
import { lowerUnit } from '../../editor/planUnit';
import { updateWeek } from '../../editor/program';
import type { Trained } from '../../editor/trained';
import type { DraftHistory } from '../../editor/useDraftHistory';
import type { KeptDraft } from '../../editor/useKeptDraft';
import { WeekSettingsDialog } from '../../editor/WeekSettingsDialog';
import { deskMenu, type DeskDialog } from './deskMenu';
import type { ResetToImported } from './useResetToImported';
import { StartButton } from '../../live/start/StartButton';
import { CheckSwitch, PlanOrCheck, useCheckView, type CheckView } from '../../planCheck/DraftCheck';
import { DraftBrief } from '../../planCheck/PlanCheckBrief';
import { useWideDesktop } from '../../ui/useDesktop';
import { t } from '../../text/text';

interface ProgramDeskProps {
  draft: ProgramDocument;
  history: DraftHistory<ProgramDocument>;
  kept: KeptDraft<ProgramDocument>;
  running: boolean;
  trained: Trained;
  week: number;
  dayId: string;
  /** The exercise the page was asked to open. */
  slotId: string | null;
  saving: boolean;
  reset: ResetToImported | null;
  onOpen: (week: number, dayId: string) => void;
  onBack: () => void;
  onExport: () => void;
  onSave: () => void;
}

/** The name, kind and note of one week. */
function OpenWeek({ week, onClose }: { week: number; onClose: () => void }) {
  const desk = useDesk();
  const { program, edit, trained } = desk;
  const actions = planActions(desk);
  const andClose = (action: () => void) => () => {
    action();
    onClose();
  };
  return (
    <WeekSettingsDialog
      program={program}
      weekNumber={week}
      trained={trained}
      onClose={onClose}
      onSave={(change) =>
        edit(
          updateWeek(program, week, change),
          t('change {word, select, cycle{cycle} other{week}} {week}', {
            word: lowerUnit(desk.unit),
            week,
          }),
        )
      }
      onDuplicate={andClose(() => actions.duplicateWeek(week))}
      onRemove={andClose(() => actions.removeWeek(week))}
      onFlatten={andClose(actions.flatten)}
    />
  );
}

/**
 * What the bar has beside undo and save: starting the day, the check and the schedule. Where there
 * is no room the last two are in its menu, and an open check has only the way back.
 */
function BarActions(
  props: ProgramDeskProps & { view: CheckView; isWide: boolean; onSchedule: () => void },
) {
  const { draft, history, week, dayId, view, isWide } = props;
  if (view.isOpen && !isWide) return <CheckSwitch view={view} />;
  return (
    <>
      {props.running && (
        <StartButton
          request={{ from: 'day', programId: draft.id, week, dayId }}
          label={t('Start day')}
          className="btn btn-secondary"
          disabled={history.dirty}
          title={history.dirty ? t('Save the program first') : undefined}
        />
      )}
      {isWide && (
        <>
          <CheckSwitch view={view} />
          <button type="button" className="btn btn-ghost" onClick={props.onSchedule}>
            <CalendarDays size={15} /> {t('Schedule')}
          </button>
        </>
      )}
    </>
  );
}

function OpenDialog({ dialog, onClose }: { dialog: DeskDialog; onClose: () => void }) {
  if (dialog === null) return null;
  if (dialog === 'techniques') return <TechniquesDialog onClose={onClose} />;
  if (dialog === 'schedule') return <ScheduleDialog onClose={onClose} />;
  if (dialog === 'settings') return <ProgramSettingsDialog onClose={onClose} />;
  return <OpenWeek week={dialog.week} onClose={onClose} />;
}

/** The program editor on a computer: weeks and days, the open day and the picked exercise. */
export function ProgramDesk(props: ProgramDeskProps) {
  const { draft, history, reset } = props;
  const desk = useDeskState({
    ...{ kind: 'program', program: draft, edit: history.edit },
    ...{ running: props.running, trained: props.trained, onOpen: props.onOpen },
    ...{ week: props.week, dayId: props.dayId, slotId: props.slotId },
  });
  const [dialog, setDialog] = useState<DeskDialog>(null);
  const view = useCheckView();
  const isWide = useWideDesktop();
  const checked = { program: draft };
  return (
    <DeskProvider value={desk}>
      <EditorBar
        title={draft.name.trim() || t('Untitled program')}
        backLabel={t('Programs')}
        history={history}
        saving={props.saving}
        canSave={history.dirty && draft.name.trim() !== ''}
        onBack={props.onBack}
        onSave={props.onSave}
        more={deskMenu({ view, isWide, reset, onDialog: setDialog, onExport: props.onExport })}
        moreNote={reset?.blocked ?? undefined}
      >
        <BarActions {...props} {...{ view, isWide }} onSchedule={() => setDialog('schedule')} />
      </EditorBar>
      <PlanOrCheck
        {...{ view, draft: checked, isDesk: true }}
        onPlace={({ week, dayId, slotId }) => {
          desk.open(week ?? desk.week, dayId ?? undefined);
          desk.select(slotId);
        }}
      >
        <Desk
          notice={<KeptDraftLine kept={props.kept} />}
          plan={<WeekTree onWeekSettings={(number) => setDialog({ week: number })} />}
          aboutDay={<DraftBrief draft={checked} isDesk onOpen={() => view.show(true)} />}
        />
      </PlanOrCheck>
      <OpenDialog dialog={dialog} onClose={() => setDialog(null)} />
    </DeskProvider>
  );
}
