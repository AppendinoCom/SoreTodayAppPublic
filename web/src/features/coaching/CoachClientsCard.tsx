import { useMutation, useQueryClient } from '@tanstack/react-query';
import { Check, Send, UserMinus, X } from 'lucide-react';
import { useState, type FormEvent } from 'react';
import { useNavigate } from 'react-router-dom';
import type { CoachProfile, CoachRelationship, CoachingPerson } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { useCapabilitiesRefresh } from '../../instance/useInstance';
import { ConfirmDialog } from '../../ui/ConfirmDialog';
import { TextField } from '../../ui/Fields';
import { useNotice } from '../../ui/Notice';
import { SectionCard } from '../../ui/States';
import { formatMemberId, personLabel } from '../../coaching/coachingFormat';
import { coachingKeys } from '../../coaching/useCoaching';
import { REQUESTS_ID } from './notificationTarget';
import { t } from '../../text/text';

function PersonLine({ person }: { person: CoachingPerson }) {
  return (
    <span className="min-w-0">
      <span className="block truncate font-semibold">{personLabel(person)}</span>
      <span className="block font-mono text-xs text-mu">{formatMemberId(person.member_id)}</span>
    </span>
  );
}

function AddClientForm() {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const notice = useNotice();
  const refreshCapabilities = useCapabilitiesRefresh();
  const [memberId, setMemberId] = useState('');
  const request = useMutation({
    mutationFn: (value: string) =>
      api.post<CoachRelationship>('/v1/coach/relationships/request', { member_id: value }),
    onSuccess: async () => {
      notice.show(t('Coaching request sent'));
      setMemberId('');
      await Promise.all([
        queryClient.invalidateQueries({ queryKey: coachingKeys.relationships }),
        refreshCapabilities(),
      ]);
    },
    onError: (error) => notice.error(error),
  });
  const submit = (event: FormEvent) => {
    event.preventDefault();
    if (memberId.trim()) request.mutate(memberId.trim());
  };
  return (
    <form onSubmit={submit} className="well flex flex-wrap items-end gap-2">
      <TextField
        className="min-w-56 flex-1"
        label={t('Add a client by member ID')}
        placeholder="ABCD-EFGH"
        value={memberId}
        onChange={(event) => setMemberId(event.target.value.toUpperCase())}
      />
      <button
        type="submit"
        className="btn btn-secondary"
        disabled={!memberId.trim() || request.isPending}
      >
        <Send size={15} /> {request.isPending ? t('Sending…') : t('Send request')}
      </button>
      <p className="w-full text-xs text-mu">
        {t(
          'Ask the lifter for the member ID shown in their Profile → Coaching. They confirm the request before you can see anything.',
        )}
      </p>
    </form>
  );
}

function IncomingRequests({
  requests,
  onDone,
}: {
  requests: CoachRelationship[];
  onDone: () => Promise<unknown>;
}) {
  const { api } = useAuth();
  const notice = useNotice();
  const answer = useMutation({
    mutationFn: ({ id, action }: { id: string; action: 'accept' | 'decline' }) =>
      api.post<CoachRelationship>(`/v1/coach/relationships/${id}/${action}`),
    onSuccess: async (_result, vars) => {
      notice.show(
        vars.action === 'accept' ? t('Coach request accepted') : t('Coach request declined'),
      );
      await onDone();
    },
    onError: (error) => notice.error(error),
  });
  if (requests.length === 0) return null;
  return (
    <div id={REQUESTS_ID} className="scroll-mt-20">
      <p className="label">{t('Coaches asking to manage you')}</p>
      {requests.map((relationship) => (
        <div
          key={relationship.id}
          className="flex flex-wrap items-center justify-between gap-3 border-b border-line py-2.5"
        >
          <PersonLine person={relationship.coach} />
          <div className="flex gap-2">
            <button
              type="button"
              className="btn btn-secondary btn-sm"
              disabled={answer.isPending}
              onClick={() => answer.mutate({ id: relationship.id, action: 'decline' })}
            >
              <X size={14} /> {t('Decline')}
            </button>
            <button
              type="button"
              className="btn btn-primary btn-sm"
              disabled={answer.isPending}
              onClick={() => answer.mutate({ id: relationship.id, action: 'accept' })}
            >
              <Check size={14} /> {t('Accept')}
            </button>
          </div>
        </div>
      ))}
    </div>
  );
}

function ActiveClients({
  clients,
  onManage,
  onUnlink,
}: {
  clients: CoachRelationship[];
  /** Null when the server would not let the coach in. */
  onManage: ((relationship: CoachRelationship) => void) | null;
  onUnlink: (relationship: CoachRelationship) => void;
}) {
  if (clients.length === 0) return <p className="text-sm text-mu">{t('No active clients yet.')}</p>;
  return (
    <ul className="divide-y divide-divider">
      {clients.map((relationship) => (
        <li key={relationship.id} className="flex flex-wrap items-center gap-3 py-3">
          <PersonLine person={relationship.client} />
          <div className="ml-auto flex flex-wrap gap-2">
            {onManage && (
              <button
                type="button"
                className="btn btn-secondary btn-sm"
                onClick={() => onManage(relationship)}
              >
                {t('Manage client')}
              </button>
            )}
            <button
              type="button"
              className="btn btn-ghost btn-sm"
              onClick={() => onUnlink(relationship)}
            >
              <UserMinus size={14} /> {t('Unlink')}
            </button>
          </div>
        </li>
      ))}
    </ul>
  );
}

function PendingList({
  title,
  items,
  actionLabel,
  busy,
  onAction,
}: {
  title: string;
  items: CoachRelationship[];
  actionLabel: string;
  busy: boolean;
  onAction: (relationship: CoachRelationship) => void;
}) {
  if (items.length === 0) return null;
  return (
    <div>
      <p className="label">{title}</p>
      {items.map((relationship) => (
        <div
          key={relationship.id}
          className="flex flex-wrap items-center justify-between gap-2 border-b border-line py-2.5"
        >
          <PersonLine person={relationship.client} />
          <button
            type="button"
            className="btn btn-secondary btn-sm"
            disabled={busy}
            onClick={() => onAction(relationship)}
          >
            {actionLabel}
          </button>
        </div>
      ))}
    </div>
  );
}

function PastLinks({ ended, profile }: { ended: CoachRelationship[]; profile: CoachProfile }) {
  if (ended.length === 0) return null;
  return (
    <details className="text-sm text-mu">
      <summary className="cursor-pointer font-medium">{t('Past links')}</summary>
      <ul className="mt-2 space-y-1">
        {ended.map((relationship) => {
          const other =
            relationship.coach.user_id === profile.user_id
              ? relationship.client
              : relationship.coach;
          return (
            <li key={relationship.id}>
              {personLabel(other)} ·{' '}
              {relationship.status === 'declined' ? t('declined') : t('ended')}
              {relationship.ended_at ? ` ${relationship.ended_at.slice(0, 10)}` : ''}
            </li>
          );
        })}
      </ul>
    </details>
  );
}

function splitRelationships(profile: CoachProfile, relationships: CoachRelationship[]) {
  return {
    incoming: relationships.filter(
      (r) => r.status === 'pending' && r.client.user_id === profile.user_id,
    ),
    clients: relationships.filter(
      (r) => r.status === 'active' && r.coach.user_id === profile.user_id,
    ),
    outgoing: relationships.filter(
      (r) => r.status === 'pending' && r.coach.user_id === profile.user_id,
    ),
    ended: relationships
      .filter(
        (r) =>
          (r.status === 'ended' || r.status === 'declined') &&
          (r.coach.user_id === profile.user_id || r.client.user_id === profile.user_id),
      )
      .slice(0, 5),
  };
}

function useClientsCard(profile: CoachProfile, relationships: CoachRelationship[]) {
  const { api, setActiveClient } = useAuth();
  const navigate = useNavigate();
  const queryClient = useQueryClient();
  const notice = useNotice();
  const [unlinking, setUnlinking] = useState<CoachRelationship | null>(null);
  const refresh = () =>
    Promise.all([
      queryClient.invalidateQueries({ queryKey: coachingKeys.relationships }),
      queryClient.invalidateQueries({ queryKey: coachingKeys.profile }),
      queryClient.invalidateQueries({ queryKey: coachingKeys.notifications }),
    ]);
  const unlink = useMutation({
    mutationFn: (id: string) => api.delete(`/v1/coach/relationships/${id}`),
    onSuccess: async () => {
      notice.show(t('Coaching link ended'));
      setUnlinking(null);
      await refresh();
    },
    onError: (error) => {
      setUnlinking(null);
      notice.error(error);
    },
  });
  const manage = (relationship: CoachRelationship) => {
    setActiveClient({
      userId: relationship.client.user_id,
      label: personLabel(relationship.client),
      memberId: relationship.client.member_id,
    });
    navigate('/');
  };
  return {
    ...splitRelationships(profile, relationships),
    unlinking,
    setUnlinking,
    unlink,
    refresh,
    manage,
  };
}

/** The client side alone: coaches asking to manage the lifter. Nothing when none ask. */
export function CoachRequestsCard({
  profile,
  relationships,
}: {
  profile: CoachProfile;
  relationships: CoachRelationship[];
}) {
  const card = useClientsCard(profile, relationships);
  if (card.incoming.length === 0) return null;
  return (
    <SectionCard title={t('Coach requests')}>
      <IncomingRequests requests={card.incoming} onDone={card.refresh} />
    </SectionCard>
  );
}

export function CoachClientsCard({
  profile,
  relationships,
  withheld,
}: {
  profile: CoachProfile;
  relationships: CoachRelationship[];
  /** The server does not let this account coach: what it has stays, nothing begins. */
  withheld: boolean;
}) {
  const card = useClientsCard(profile, relationships);
  return (
    <SectionCard
      title={t('Clients')}
      description={t('People whose plan you manage and whose training you can see.')}
    >
      <div className="space-y-4">
        <IncomingRequests requests={card.incoming} onDone={card.refresh} />
        {!withheld && <AddClientForm />}
        <ActiveClients
          clients={card.clients}
          onManage={withheld ? null : card.manage}
          onUnlink={card.setUnlinking}
        />
        <PendingList
          title={t('Waiting for confirmation')}
          items={card.outgoing}
          actionLabel={t('Cancel request')}
          busy={card.unlink.isPending}
          onAction={(relationship) => card.unlink.mutate(relationship.id)}
        />
        <PastLinks ended={card.ended} profile={profile} />
      </div>
      <ConfirmDialog
        open={card.unlinking !== null}
        title={t('Unlink client?')}
        body={
          card.unlinking
            ? t(
                '{client} will lose their coach access and will be notified. Their plan and workouts stay in their account.',
                { client: personLabel(card.unlinking.client) },
              )
            : null
        }
        confirmLabel={t('Unlink client')}
        danger
        busy={card.unlink.isPending}
        onCancel={() => card.setUnlinking(null)}
        onConfirm={() => card.unlinking && card.unlink.mutate(card.unlinking.id)}
      />
    </SectionCard>
  );
}
