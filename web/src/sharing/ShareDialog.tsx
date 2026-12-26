import { ExternalLink, Globe, Link2, RefreshCw } from 'lucide-react';
import { useState } from 'react';
import type { Share } from '../api/types';
import { isWithheld, useCapabilities } from '../instance/useInstance';
import { withheldText } from '../instance/capabilityText';
import { formatDateTime } from '../lib/format';
import { CopyField } from '../ui/CopyKit';
import { TextField } from '../ui/Fields';
import { useNotice } from '../ui/Notice';
import { Modal } from '../ui/Overlay';
import { SwitchRow } from '../ui/SettingsKit';
import { Spinner } from '../ui/States';
import { QrCode } from './QrCode';
import { sharesSource, useMyShares, useShareMutations, type ShareSource } from './shareApi';
import { t } from '../text/text';

interface ShareDialogProps {
  open: boolean;
  source: ShareSource;
  /** What the plan is called; the link's name until the lifter changes it. */
  name: string;
  onClose: () => void;
}

function ListedSwitch({
  listed,
  onChange,
}: {
  listed: boolean;
  onChange: (listed: boolean) => void;
}) {
  return (
    <SwitchRow
      icon={Globe}
      title={t('List in the public library')}
      subtitle={
        listed
          ? t('Anyone can find it in the library.')
          : t('Only people with the link can open it.')
      }
      checked={listed}
      onChange={onChange}
    />
  );
}

function NewLinkForm({
  name,
  busy,
  onCreate,
  onCancel,
}: {
  name: string;
  busy: boolean;
  onCreate: (input: { name: string; author: string; listed: boolean }) => void;
  onCancel: () => void;
}) {
  const [title, setTitle] = useState(name);
  const [author, setAuthor] = useState('');
  const [listed, setListed] = useState(false);
  return (
    <form
      className="space-y-4"
      onSubmit={(event) => {
        event.preventDefault();
        onCreate({ name: title.trim(), author: author.trim(), listed });
      }}
    >
      <TextField
        label={t('Name')}
        value={title}
        maxLength={200}
        onChange={(e) => setTitle(e.target.value)}
      />
      <TextField
        label={t('Author')}
        hint={t('Shown on the page. Leave empty to show no name.')}
        value={author}
        maxLength={80}
        onChange={(e) => setAuthor(e.target.value)}
      />
      <div className="card card-rows">
        <ListedSwitch listed={listed} onChange={setListed} />
      </div>
      <p className="text-xs text-mu">
        {t(
          'The link shows a copy of the plan as it is now, without weights or history. Later edits appear when you refresh the link.',
        )}
      </p>
      <div className="flex justify-end gap-2">
        <button type="button" className="btn btn-secondary" onClick={onCancel}>
          {t('Cancel')}
        </button>
        <button type="submit" className="btn btn-primary" disabled={busy || !title.trim()}>
          <Link2 size={16} /> {t('Create link')}
        </button>
      </div>
    </form>
  );
}

function RevokeControl({ share, onRevoked }: { share: Share; onRevoked: () => void }) {
  const notice = useNotice();
  const { revoke } = useShareMutations();
  const [confirming, setConfirming] = useState(false);
  if (!confirming) {
    return (
      <button
        type="button"
        className="btn btn-ghost btn-sm text-rd"
        onClick={() => setConfirming(true)}
      >
        {t('Revoke link')}
      </button>
    );
  }
  return (
    <span className="flex flex-wrap items-center gap-2">
      <span className="text-sm text-mu">{t('The page stops working for everyone.')}</span>
      <button
        type="button"
        className="btn btn-danger btn-sm"
        disabled={revoke.isPending}
        onClick={() =>
          revoke
            .mutateAsync(share.id)
            .then(() => {
              notice.show(t('Link revoked'));
              onRevoked();
            })
            .catch((error: unknown) => notice.error(error))
        }
      >
        {t('Revoke link')}
      </button>
      <button type="button" className="btn btn-ghost btn-sm" onClick={() => setConfirming(false)}>
        {t('Keep it')}
      </button>
    </span>
  );
}

function LinkDetails({ share, onClose }: { share: Share; onClose: () => void }) {
  const notice = useNotice();
  const { change, refresh } = useShareMutations();
  const run = (work: Promise<unknown>, done: string) =>
    work.then(() => notice.show(done)).catch((error: unknown) => notice.error(error));
  return (
    <div className="space-y-4">
      <div className="flex flex-col items-center gap-4 sm:flex-row sm:items-start">
        <QrCode
          value={share.url}
          label={t('QR code of the link to {name}', { name: share.name })}
        />
        <div className="w-full min-w-0 flex-1 space-y-3">
          <CopyField label={t('Link')} value={share.url} />
          <a className="btn btn-secondary btn-sm" href={share.url} target="_blank" rel="noreferrer">
            <ExternalLink size={14} /> {t('Open page')}
          </a>
        </div>
      </div>
      <div className="card card-rows">
        <ListedSwitch
          listed={share.listed}
          onChange={(listed) =>
            void run(
              change.mutateAsync({ id: share.id, listed }),
              listed ? t('Listed in the library') : t('Taken out of the library'),
            )
          }
        />
        <div className="flex items-center gap-3.5 px-4 py-[13px]">
          <span className="min-w-0 flex-1">
            <span className="block text-[15px] font-medium">{t('Snapshot')}</span>
            <span className="mt-0.5 block text-xs text-mu">
              {t('Taken {when}', { when: formatDateTime(share.updated_at) })}
            </span>
          </span>
          <button
            type="button"
            className="btn btn-secondary btn-sm"
            disabled={refresh.isPending}
            onClick={() =>
              void run(refresh.mutateAsync(share.id), t('Link shows the plan as it is now'))
            }
          >
            {refresh.isPending ? <Spinner /> : <RefreshCw size={14} />} {t('Refresh')}
          </button>
        </div>
      </div>
      <div className="flex flex-wrap items-center justify-between gap-2">
        <RevokeControl share={share} onRevoked={onClose} />
        <button type="button" className="btn btn-primary" onClick={onClose}>
          {t('Done')}
        </button>
      </div>
    </div>
  );
}

/** Makes or shows the public link of a program, some routines or a folder (ADR 0004). */
export function ShareDialog({ open, source, name, onClose }: ShareDialogProps) {
  const notice = useNotice();
  const capabilities = useCapabilities();
  const mine = useMyShares(open);
  const { create } = useShareMutations();
  const existing = mine.data?.shares.find((share) => sharesSource(share, source)) ?? null;
  const withheld = isWithheld(capabilities.data, 'publish');
  let body;
  if (mine.isPending) body = <Spinner />;
  else if (existing) body = <LinkDetails share={existing} onClose={onClose} />;
  else if (withheld) body = <p className="text-sm text-mu">{withheldText('publish')}</p>;
  else
    body = (
      <NewLinkForm
        name={name}
        busy={create.isPending}
        onCancel={onClose}
        onCreate={({ name: title, author, listed }) =>
          create
            .mutateAsync({ source, name: title, author_name: author || null, listed })
            .catch((error: unknown) => notice.error(error))
        }
      />
    );
  return (
    <Modal
      open={open}
      title={
        existing ? t('Link to “{name}”', { name: existing.name }) : t('Share “{name}”', { name })
      }
      onClose={onClose}
    >
      {body}
    </Modal>
  );
}
