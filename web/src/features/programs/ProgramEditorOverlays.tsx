import type { NavigateFunction } from 'react-router-dom';
import { ConfirmDialogs, WeekDialog } from './ProgramEditorDialogs';
import type { useProgramDialogState, useProgramStructure } from './useProgramEditor';

export function ProgramEditorOverlays({
  dialogs,
  structure,
  navigate,
}: {
  dialogs: ReturnType<typeof useProgramDialogState>;
  structure: ReturnType<typeof useProgramStructure>;
  navigate: NavigateFunction;
}) {
  const { setDeleteDayId, deleteDayId, setLeaveOpen } = dialogs;
  return (
    <>
      <WeekDialog state={dialogs.weekDialogState} />
      <ConfirmDialogs
        deleteDay={dialogs.deleteDay}
        onCancelDeleteDay={() => setDeleteDayId(null)}
        onConfirmDeleteDay={() => {
          structure.removeDayAction(deleteDayId ?? '');
          setDeleteDayId(null);
        }}
        leaveOpen={dialogs.leaveOpen}
        onCancelLeave={() => setLeaveOpen(false)}
        onConfirmLeave={() => {
          setLeaveOpen(false);
          navigate('/workouts/programs');
        }}
      />
    </>
  );
}

export { WeekDialog };
