import { Layers, LibraryBig, Link2, Plus, Upload } from 'lucide-react';
import { useState } from 'react';
import { Link } from 'react-router-dom';
import type { ProgramSummary } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { ManagedBanner } from '../../coaching/CoachBanner';
import { useManagedByCoach } from '../../coaching/useCoaching';
import { OpenLinkDialog } from '../../sharing/OpenLinkDialog';
import { ShareDialog } from '../../sharing/ShareDialog';
import { ConfirmDialog } from '../../ui/ConfirmDialog';
import { Menu } from '../../ui/Menu';
import { EmptyState, ErrorState, PageHeader, PageLoader } from '../../ui/States';
import { useOpenFromAddress } from '../../ui/useOpenFromAddress';
import { RunConfirm } from '../../programs/RunControls';
import { switchQuestion } from '../../programs/runText';
import { useRunWrites } from '../../programs/useRunWrites';
import { NewProgramDialog } from './NewProgramDialog';
import { ProgramsList } from './ProgramRows';
import { usePlanFileImport } from '../../planFiles/usePlanFileImport';
import { useProgramsPage } from './useProgramsPage';
import { planText } from '../../text/planTexts';
import { t } from '../../text/text';

const ReadyMadeLink = () => (
  <Link to="/workouts/ready-made" className="btn btn-secondary">
    <LibraryBig size={16} /> {t('Ready-made plans')}
  </Link>
);

function ProgramsHeader({
  readOnly,
  files,
  onOpenLink,
  onNew,
}: {
  readOnly: boolean;
  files: ReturnType<typeof usePlanFileImport>;
  onOpenLink: () => void;
  onNew: () => void;
}) {
  return (
    <PageHeader
      title={t('Programs')}
      subtitle={readOnly ? t('Programs prepared for you by your coach.') : undefined}
      actions={
        readOnly ? undefined : (
          <>
            <ReadyMadeLink />
            <button type="button" className="btn btn-primary" onClick={onNew}>
              <Plus size={16} /> {t('New program')}
            </button>
            <Menu
              label={t('More for programs')}
              items={[
                {
                  ...{ label: t('Import plan'), icon: <Upload size={15} /> },
                  ...{ disabled: files.pending, onSelect: files.choose },
                },
                { label: t('Open a link'), icon: <Link2 size={15} />, onSelect: onOpenLink },
              ]}
            />
          </>
        )
      }
    />
  );
}

function EmptyPrograms({ readOnly, onNew }: { readOnly: boolean; onNew: () => void }) {
  return (
    <EmptyState
      icon={<Layers size={20} />}
      title={t('No programs yet')}
      body={
        readOnly
          ? t('Your coach has not prepared a program yet.')
          : t(
              'Add a ready-made plan, build a split with weeks and deloads, or import a plan file shared from the app or the web.',
            )
      }
      action={
        readOnly ? undefined : (
          <div className="flex flex-wrap justify-center gap-2 lg:justify-start">
            <ReadyMadeLink />
            <button type="button" className="btn btn-secondary" onClick={onNew}>
              <Plus size={16} /> {t('New program')}
            </button>
          </div>
        )
      }
    />
  );
}

function ProgramsDialogs({ page }: { page: ReturnType<typeof useProgramsPage> }) {
  const { deleting, setDeleting, creating, setCreating, create, remove } = page;
  return (
    <>
      <ConfirmDialog
        open={deleting !== null}
        title={t('Delete program?')}
        body={t(
          '“{name}” will be deleted on every device. Workouts already done keep their own copy of the plan.',
          { name: planText(deleting?.name ?? '') },
        )}
        confirmLabel={t('Delete program')}
        danger
        busy={remove.isPending}
        onCancel={() => setDeleting(null)}
        onConfirm={() => deleting && remove.mutate(deleting.id)}
      />
      {creating && (
        <NewProgramDialog
          busy={create.isPending}
          onCreate={(plan) => create.mutate(plan)}
          onClose={() => setCreating(false)}
        />
      )}
    </>
  );
}

/** Asks before the program followed changes. */
function UseProgram({
  program,
  followed,
  onClose,
}: {
  program: ProgramSummary;
  followed: ProgramSummary | undefined;
  onClose: () => void;
}) {
  const { start } = useRunWrites();
  return (
    <RunConfirm
      question={switchQuestion(planText(program.name), followed ? planText(followed.name) : null)}
      busy={start.isPending}
      onYes={() => start.mutate({ program_id: program.id }, { onSettled: onClose })}
      onClose={onClose}
    />
  );
}

export function ProgramsPage() {
  const managed = useManagedByCoach();
  const readOnly = managed.managed || managed.loading;
  const { activeClient } = useAuth();
  const [sharing, setSharing] = useState<ProgramSummary | null>(null);
  const [using, setUsing] = useState<ProgramSummary | null>(null);
  const files = usePlanFileImport();
  const page = useProgramsPage();
  const onNew = () => page.setCreating(true);
  const [asksLink, setAsksLink] = useState(false);
  useOpenFromAddress('new', onNew);
  useOpenFromAddress('link', () => setAsksLink(true));

  if (page.programs.isPending) return <PageLoader />;
  if (page.programs.isError)
    return <ErrorState error={page.programs.error} onRetry={() => void page.programs.refetch()} />;
  const { programs } = page.programs.data;
  const followed = programs.find((program) => program.run?.is_active);
  return (
    <>
      <ManagedBanner coach={managed.coach} />
      <ProgramsHeader {...{ readOnly, files, onNew }} onOpenLink={() => setAsksLink(true)} />
      {files.element}
      {asksLink && !readOnly && <OpenLinkDialog onClose={() => setAsksLink(false)} />}
      {programs.length === 0 ? (
        <EmptyPrograms readOnly={readOnly} onNew={onNew} />
      ) : (
        <ProgramsList
          programs={programs}
          activeId={followed?.id ?? null}
          readOnly={readOnly}
          onUse={setUsing}
          onDuplicate={(program) => page.duplicate.mutate(program)}
          onDelete={page.setDeleting}
          // The plan of a client is not the coach's to share.
          onShare={activeClient ? undefined : setSharing}
        />
      )}
      {!readOnly && <ProgramsDialogs page={page} />}
      {using && <UseProgram program={using} followed={followed} onClose={() => setUsing(null)} />}
      {sharing && (
        <ShareDialog
          open
          source={{ program_id: sharing.id }}
          name={sharing.name}
          onClose={() => setSharing(null)}
        />
      )}
    </>
  );
}
