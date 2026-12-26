import { useMutation, useQueryClient } from '@tanstack/react-query';
import { Mail, Plus, Trash2 } from 'lucide-react';
import { useState, type FormEvent } from 'react';
import type { CoachInvite, CreatedCoachInvite } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { useCapabilitiesRefresh } from '../../instance/useInstance';
import { formatDateTime } from '../../lib/format';
import { ConfirmDialog } from '../../ui/ConfirmDialog';
import { SelectField, TextField } from '../../ui/Fields';
import { useNotice } from '../../ui/Notice';
import { QrCode } from '../../ui/QrCode';
import { SectionCard } from '../../ui/States';
import { Status, type StatusTone } from '../../ui/Status';
import { CopyField } from '../../ui/CopyKit';
import { coachingKeys, useCoachInvites } from '../../coaching/useCoaching';
import { countOfDays } from '../../text/counts';
import { t } from '../../text/text';

const STATUS: Record<CoachInvite['status'], { label: string; tone: StatusTone }> = {
  pending: { label: t('Pending'), tone: 'ac' },
  accepted: { label: t('Accepted'), tone: 'ok' },
  revoked: { label: t('Revoked'), tone: 'bad' },
  expired: { label: t('Expired'), tone: 'quiet' },
};

const VALID_DAYS = [7, 14, 30, 90];

function InviteCreated({ invite }: { invite: CreatedCoachInvite }) {
  const subject = encodeURIComponent(t('Train with me on Sore Today'));
  const body = encodeURIComponent(
    t(
      'Hi,\n\njoin me on Sore Today so I can prepare your workouts and follow your training:\n{url}\n\nAfter signing in, confirm the invite and we are connected.',
      { url: invite.url },
    ),
  );
  const mailto = invite.email
    ? `mailto:${encodeURIComponent(invite.email)}?subject=${subject}&body=${body}`
    : `mailto:?subject=${subject}&body=${body}`;
  return (
    <div className="flex flex-col gap-4 sm:flex-row sm:gap-6">
      <QrCode text={invite.url} label={t('QR code of the invite link')} />
      <div className="min-w-0 flex-1 space-y-3">
        <Status tone="ok">{t('Invite link ready')}</Status>
        <CopyField label={t('Invite link')} value={invite.url} />
        <a className="btn btn-secondary btn-sm" href={mailto}>
          <Mail size={14} /> {t('Open in mail app')}
        </a>
        <p className="text-xs text-mu">
          {t(
            'Show the code or send the link; no e-mail is sent automatically. It works once, until {expires}.',
            { expires: formatDateTime(invite.expires_at) },
          )}
        </p>
      </div>
    </div>
  );
}

function InviteRow({
  invite,
  onRevoke,
}: {
  invite: CoachInvite;
  onRevoke: (invite: CoachInvite) => void;
}) {
  return (
    <div className="flex flex-wrap items-center justify-between gap-2 border-b border-line py-2.5">
      <div className="min-w-0">
        <p className="truncate text-sm font-medium">
          {invite.email ?? t('Link without an e-mail')}
        </p>
        <p className="text-xs text-mu">
          {t('Created {created} · until {expires}', {
            created: formatDateTime(invite.created_at),
            expires: formatDateTime(invite.expires_at),
          })}
        </p>
      </div>
      <div className="flex items-center gap-2">
        <Status tone={STATUS[invite.status].tone}>{STATUS[invite.status].label}</Status>
        {invite.status === 'pending' && (
          <button
            type="button"
            className="btn btn-ghost btn-icon text-mu hover:text-rd"
            aria-label={t('Revoke invite')}
            onClick={() => onRevoke(invite)}
          >
            <Trash2 size={15} />
          </button>
        )}
      </div>
    </div>
  );
}

function InviteList({
  invites,
  onRevoke,
}: {
  invites: CoachInvite[];
  onRevoke: (invite: CoachInvite) => void;
}) {
  if (invites.length === 0) return null;
  return (
    <div>
      <p className="label">{t('Your invite links')}</p>
      {invites.map((invite) => (
        <InviteRow key={invite.id} invite={invite} onRevoke={onRevoke} />
      ))}
    </div>
  );
}

function InviteForm({ onCreated }: { onCreated: (invite: CreatedCoachInvite) => void }) {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const notice = useNotice();
  const refreshCapabilities = useCapabilitiesRefresh();
  const [email, setEmail] = useState('');
  const [days, setDays] = useState('14');
  const create = useMutation({
    mutationFn: () =>
      api.post<CreatedCoachInvite>('/v1/coach/invites', {
        ...(email.trim() ? { email: email.trim() } : {}),
        expires_in_days: Number(days),
      }),
    onSuccess: async (invite) => {
      onCreated(invite);
      setEmail('');
      notice.show(t('Invite link created'));
      await Promise.all([
        queryClient.invalidateQueries({ queryKey: coachingKeys.invites }),
        refreshCapabilities(),
      ]);
    },
    onError: (error) => notice.error(error),
  });
  const submit = (event: FormEvent) => {
    event.preventDefault();
    create.mutate();
  };
  return (
    <form onSubmit={submit} className="well flex flex-wrap items-end gap-2">
      <TextField
        className="min-w-56 flex-1"
        label={t('E-mail (optional, used for the mail button)')}
        type="email"
        placeholder="client@example.com"
        value={email}
        onChange={(event) => setEmail(event.target.value)}
      />
      <SelectField
        className="w-36"
        label={t('Valid for')}
        value={days}
        options={VALID_DAYS.map((count) => ({ value: `${count}`, label: countOfDays(count) }))}
        onChange={(event) => setDays(event.target.value)}
      />
      <button type="submit" className="btn btn-secondary" disabled={create.isPending}>
        <Plus size={15} /> {create.isPending ? t('Creating…') : t('Create invite link')}
      </button>
    </form>
  );
}

export function CoachInvitesCard() {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const notice = useNotice();
  const invites = useCoachInvites();
  const [created, setCreated] = useState<CreatedCoachInvite | null>(null);
  const [revoking, setRevoking] = useState<CoachInvite | null>(null);
  const revoke = useMutation({
    mutationFn: (id: string) => api.delete(`/v1/coach/invites/${id}`),
    onSuccess: async () => {
      setRevoking(null);
      notice.show(t('Invite link revoked'));
      await queryClient.invalidateQueries({ queryKey: coachingKeys.invites });
    },
    onError: (error) => {
      setRevoking(null);
      notice.error(error);
    },
  });
  return (
    <SectionCard
      title={t('Invite by link')}
      description={t(
        'For someone new to Sore Today: they sign up from the link, confirm it, and land in your client list.',
      )}
    >
      <div className="space-y-4">
        <InviteForm onCreated={setCreated} />
        {created && <InviteCreated invite={created} />}
        <InviteList invites={invites.data?.invites ?? []} onRevoke={setRevoking} />
      </div>
      <ConfirmDialog
        open={revoking !== null}
        title={t('Revoke invite link?')}
        body={t('Anyone who opens this link afterwards will not be able to accept it.')}
        confirmLabel={t('Revoke link')}
        danger
        busy={revoke.isPending}
        onCancel={() => setRevoking(null)}
        onConfirm={() => revoking && revoke.mutate(revoking.id)}
      />
    </SectionCard>
  );
}
