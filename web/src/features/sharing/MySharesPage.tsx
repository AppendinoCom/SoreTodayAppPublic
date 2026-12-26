import { Globe, Link2 } from 'lucide-react';
import { useState } from 'react';
import { Link } from 'react-router-dom';
import type { Share } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { formatDateTime } from '../../lib/format';
import { EmptyState, ErrorState, PageHeader, PageLoader } from '../../ui/States';
import { describeShare } from '../../sharing/planPreview';
import { ShareDialog } from '../../sharing/ShareDialog';
import { useMyShares, type ShareSource } from '../../sharing/shareApi';
import { t } from '../../text/text';

function sourceOf(share: Share): ShareSource {
  if (share.source.program_id) return { program_id: share.source.program_id };
  if (share.source.folder_id) return { folder_id: share.source.folder_id };
  return { routine_ids: share.source.routine_ids };
}

function ShareRow({ share, onOpen }: { share: Share; onOpen: () => void }) {
  return (
    <button
      type="button"
      onClick={onOpen}
      className="flex w-full items-center gap-3.5 px-4 py-3 text-left transition-colors hover:bg-seg/50 lg:py-2.5 lg:hover:bg-hover"
    >
      <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-[10px] bg-acl text-acd lg:hidden">
        {share.listed ? <Globe size={16} aria-hidden /> : <Link2 size={16} aria-hidden />}
      </span>
      <span className="min-w-0 flex-1">
        <span className="block truncate text-[15px] font-medium lg:text-[13.5px]">
          {share.name}
        </span>
        <span className="mt-0.5 block truncate text-xs text-mu">
          {describeShare(share)} · {share.listed ? t('In the library') : t('Link only')} ·{' '}
          {t('Snapshot {when}', { when: formatDateTime(share.updated_at) })}
        </span>
      </span>
    </button>
  );
}

/** Workouts › Shared: every public link the lifter made, to copy, list, refresh or revoke. */
export function MySharesPage() {
  const { activeClient } = useAuth();
  const query = useMyShares(activeClient === null);
  const [open, setOpen] = useState<Share | null>(null);
  if (activeClient) {
    return (
      <EmptyState
        icon={<Link2 />}
        title={t('Links are your own')}
        body={t(
          'Links you share are not part of {client}’s account. Stop managing the client to see yours.',
          { client: activeClient.label },
        )}
      />
    );
  }
  if (query.isPending) return <PageLoader />;
  if (query.isError) return <ErrorState error={query.error} onRetry={() => void query.refetch()} />;
  const shares = query.data.shares;
  return (
    <>
      <PageHeader
        title={t('Shared')}
        subtitle={t('Public links to your programs and routines. Anyone with a link can open it.')}
        actions={
          <Link to="/library" className="btn btn-secondary">
            <Globe size={16} /> {t('Library')}
          </Link>
        }
      />
      {shares.length === 0 ? (
        <EmptyState
          icon={<Link2 />}
          title={t('Nothing shared yet')}
          body={t(
            'Use the share button on a program, a routine or a folder to make a link and a QR code.',
          )}
        />
      ) : (
        <div className="card card-rows">
          {shares.map((share) => (
            <ShareRow key={share.id} share={share} onOpen={() => setOpen(share)} />
          ))}
        </div>
      )}
      {open && (
        <ShareDialog open source={sourceOf(open)} name={open.name} onClose={() => setOpen(null)} />
      )}
    </>
  );
}
