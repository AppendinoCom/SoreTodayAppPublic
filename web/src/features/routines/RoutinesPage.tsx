import { Download, Link2, Share, Upload } from 'lucide-react';
import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../../auth/AuthProvider';
import { ErrorState, PageLoader } from '../../ui/States';
import { ManagedBanner } from '../../coaching/CoachBanner';
import { useManagedByCoach } from '../../coaching/useCoaching';
import { OpenLinkDialog } from '../../sharing/OpenLinkDialog';
import { ShareDialog } from '../../sharing/ShareDialog';
import type { ShareTarget } from '../../sharing/shareApi';
import type { Routine, RoutineFolder } from '../../api/types';
import { usePlanExport } from '../../planFiles/usePlanExport';
import { usePlanFileImport } from '../../planFiles/usePlanFileImport';
import type { MenuItem } from '../../ui/Menu';
import { RoutinesDialogs } from './RoutinesDialogs';
import { RoutineSections, RoutinesHeader } from './RoutinesSections';
import { useRoutinesPage, type RoutinesPageState } from './useRoutinesPage';
import { countOfRoutines } from '../../text/counts';
import { t } from '../../text/text';

/** A link or a file of several routines, or a file brought in: what the page's menu offers. */
function usePageMenu(
  { routines, setDialog }: RoutinesPageState,
  options: { readOnly: boolean; mayShare: boolean; onImport: () => void; onOpenLink: () => void },
): MenuItem[] {
  const hasRoutines = (routines.data?.routines.length ?? 0) > 0;
  const choose = (to: 'share' | 'export') => () => setDialog({ kind: 'choose', to });
  return [
    ...(options.readOnly
      ? []
      : [
          { label: t('Import plan'), icon: <Upload size={15} />, onSelect: options.onImport },
          { label: t('Open a link'), icon: <Link2 size={15} />, onSelect: options.onOpenLink },
        ]),
    ...(hasRoutines && options.mayShare
      ? [{ label: t('Link to routines'), icon: <Share size={15} />, onSelect: choose('share') }]
      : []),
    ...(hasRoutines
      ? [{ label: t('Export routines'), icon: <Download size={15} />, onSelect: choose('export') }]
      : []),
  ];
}

/** The link of what is picked and the plan files, for one routine, several or a folder. */
function useGivingAway() {
  const [sharing, setSharing] = useState<ShareTarget | null>(null);
  const exportPlan = usePlanExport();
  const onChosen = (chosen: Routine[], to: 'share' | 'export') => {
    const ids = chosen.map(({ id }) => id);
    if (to === 'export') return void exportPlan({ routines: ids });
    const name = chosen.length === 1 ? chosen[0]!.name : countOfRoutines(chosen.length);
    setSharing({ source: { routine_ids: ids }, name });
  };
  return {
    ...{ sharing, setSharing, onChosen },
    onExport: ({ id }: Routine) => void exportPlan({ routines: [id] }),
    onExportFolder: ({ id }: RoutineFolder) => void exportPlan({ folder: id }),
  };
}

export function RoutinesPage() {
  const navigate = useNavigate();
  const managed = useManagedByCoach();
  const readOnly = managed.managed || managed.loading;
  const page = useRoutinesPage();
  const files = usePlanFileImport();
  const giving = useGivingAway();
  // The plan of a client is not the coach's to share.
  const mayShare = !useAuth().activeClient;
  const [asksLink, setAsksLink] = useState(false);
  const more = usePageMenu(page, {
    ...{ readOnly, mayShare, onImport: files.choose },
    onOpenLink: () => setAsksLink(true),
  });
  const { routines, setDialog, actions } = page;
  if (routines.isPending) return <PageLoader />;
  if (routines.isError)
    return <ErrorState error={routines.error} onRetry={() => void routines.refetch()} />;
  const folders = page.folders.data?.folders ?? [];
  return (
    <>
      <ManagedBanner coach={managed.coach} />
      <RoutinesHeader
        {...{ readOnly, more }}
        onNewFolder={() => setDialog({ kind: 'newFolder' })}
        onNew={() => navigate('/workouts/routines/new')}
      />
      {files.element}
      {asksLink && <OpenLinkDialog onClose={() => setAsksLink(false)} />}
      <RoutineSections
        routines={routines.data.routines}
        folders={folders}
        readOnly={readOnly}
        onShare={mayShare ? giving.setSharing : undefined}
        onExport={giving.onExport}
        onExportFolder={giving.onExportFolder}
        {...(!readOnly && {
          onDuplicate: actions.duplicate,
          onMove: (routine) => setDialog({ kind: 'moveRoutine', routine }),
          onDelete: (routine) => setDialog({ kind: 'deleteRoutine', routine }),
          onArrange: actions.arrange,
          onRenameFolder: (folder) => setDialog({ kind: 'renameFolder', folder }),
          onDeleteFolder: (folder) => setDialog({ kind: 'deleteFolder', folder }),
        })}
      />
      {giving.sharing && (
        <ShareDialog
          open
          source={giving.sharing.source}
          name={giving.sharing.name}
          onClose={() => giving.setSharing(null)}
        />
      )}
      <RoutinesDialogs
        {...{ page, folders }}
        routines={routines.data.routines}
        onChosen={giving.onChosen}
      />
    </>
  );
}
