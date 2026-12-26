import { ArrowLeft, Check, TriangleAlert } from 'lucide-react';
import { useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import { ApiProblem } from '../../../api/client';
import type { ProgramUpdate } from '../../../api/types';
import { ConfirmDialog } from '../../../ui/ConfirmDialog';
import { NoticeLine } from '../../../ui/NoticeLine';
import { PageColumns } from '../../../ui/PageColumns';
import { EmptyState, ErrorState, PageHeader, PageLoader } from '../../../ui/States';
import { OwnExercises, WhatChanges } from './UpdateLists';
import { STAYS, versionsText } from './updateText';
import { useSlots, useUpdatePreview, useUpdateWrites } from './useProgramUpdatePage';
import { t } from '../../../text/text';

const Back = () => (
  <Link to="/workouts/programs" className="link inline-flex items-center gap-1 text-sm">
    <ArrowLeft size={14} aria-hidden /> {t('Programs')}
  </Link>
);

/** `/workouts/programs/:id/update`: what a newer version of a program changes, and taking it. */
export function ProgramUpdatePage() {
  const { id = '' } = useParams();
  const query = useUpdatePreview(id);
  if (query.isPending) return <PageLoader label={t('Comparing the versions…')} />;
  if (query.isError) {
    const isGone = query.error instanceof ApiProblem && query.error.status === 404;
    return (
      <>
        <PageHeader title={t('Update')} back={<Back />} />
        {isGone ? (
          <EmptyState title={t('This program is up to date')} />
        ) : (
          <ErrorState error={query.error} onRetry={() => void query.refetch()} />
        )}
      </>
    );
  }
  return <Update key={id} update={query.data} />;
}

function Update({ update }: { update: ProgramUpdate }) {
  /** The slots whose changes the lifter does not take. */
  const left = useSlots();
  /** The slots the new version lacks that go. */
  const removed = useSlots();
  const writes = useUpdateWrites(update);
  const take = () => writes.apply.mutate({ left: [...left.slots], removed: [...removed.slots] });
  const isLosing = update.kind === 'losesEdits';
  const changes = <WhatChanges update={update} left={left} />;
  return (
    <>
      <PageHeader
        title={t('Update {name}', { name: update.name })}
        desktopMeta={versionsText(update)}
        subtitle={versionsText(update)}
        back={<Back />}
        actions={
          <UpdateActions
            update={update}
            busy={writes.apply.isPending}
            onTake={take}
            onKeep={() => void writes.keep()}
          />
        }
      />
      <NoticeLine
        icon={isLosing ? TriangleAlert : Check}
        tone={isLosing ? 'bad' : 'ac'}
        className="mb-6 max-w-3xl"
      >
        {STAYS[update.kind]}
      </NoticeLine>
      {update.own.length > 0 ? (
        <PageColumns main={changes} aside={<OwnExercises update={update} removed={removed} />} />
      ) : (
        changes
      )}
    </>
  );
}

function UpdateActions({
  update,
  busy,
  onTake,
  onKeep,
}: {
  update: ProgramUpdate;
  busy: boolean;
  onTake: () => void;
  onKeep: () => void;
}) {
  const [asking, setAsking] = useState(false);
  if (update.kind !== 'losesEdits')
    return (
      <button type="button" className="btn btn-primary" disabled={busy} onClick={onTake}>
        {busy ? t('Updating…') : t('Update program')}
      </button>
    );
  return (
    <>
      <button
        type="button"
        className="btn btn-secondary"
        disabled={busy}
        onClick={() => setAsking(true)}
      >
        {t('Replace my version')}
      </button>
      <button type="button" className="btn btn-primary" disabled={busy} onClick={onKeep}>
        {t('Keep my version')}
      </button>
      <ConfirmDialog
        open={asking}
        title={t('Replace your version?')}
        body={t('Your own changes to {name} are lost. This cannot be undone.', {
          name: update.name,
        })}
        confirmLabel={t('Replace my version')}
        danger
        busy={busy}
        onCancel={() => setAsking(false)}
        onConfirm={onTake}
      />
    </>
  );
}
