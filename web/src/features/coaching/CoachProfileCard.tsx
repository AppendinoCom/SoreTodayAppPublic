import { useMutation, useQueryClient } from '@tanstack/react-query';
import { GraduationCap, Save } from 'lucide-react';
import { useEffect, useState } from 'react';
import type { ActiveCoach, CoachProfile } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { CopyField } from '../../ui/CopyKit';
import { formatSince } from '../../lib/format';
import { ConfirmDialog } from '../../ui/ConfirmDialog';
import { TextField } from '../../ui/Fields';
import { useNotice } from '../../ui/Notice';
import { NoticeLine } from '../../ui/NoticeLine';
import { SectionCard } from '../../ui/States';
import { formatMemberId, personLabel } from '../../coaching/coachingFormat';
import { coachingKeys } from '../../coaching/useCoaching';
import { rich } from '../../text/rich';
import { t } from '../../text/text';

function useRefreshCoaching() {
  const queryClient = useQueryClient();
  return () =>
    Promise.all([
      queryClient.invalidateQueries({ queryKey: coachingKeys.profile }),
      queryClient.invalidateQueries({ queryKey: coachingKeys.relationships }),
      queryClient.invalidateQueries({ queryKey: coachingKeys.notifications }),
    ]);
}

function DisplayNameForm({ profile }: { profile: CoachProfile }) {
  const { api } = useAuth();
  const notice = useNotice();
  const refresh = useRefreshCoaching();
  const [name, setName] = useState(profile.display_name ?? '');
  useEffect(() => setName(profile.display_name ?? ''), [profile.display_name]);
  const save = useMutation({
    mutationFn: (displayName: string | null) =>
      api.patch<CoachProfile>('/v1/coach/profile', { display_name: displayName }),
    onSuccess: async () => {
      notice.show(t('Display name saved'));
      await refresh();
    },
    onError: (error) => notice.error(error),
  });
  const dirty = name.trim() !== (profile.display_name ?? '');
  return (
    <div className="flex flex-wrap items-end gap-2">
      <TextField
        className="min-w-56 flex-1"
        label={t('Display name')}
        placeholder={t('Shown to your coach or clients')}
        maxLength={80}
        value={name}
        onChange={(event) => setName(event.target.value)}
      />
      <button
        type="button"
        className="btn btn-secondary"
        disabled={!dirty || save.isPending}
        onClick={() => save.mutate(name.trim() || null)}
      >
        <Save size={15} /> {save.isPending ? t('Saving…') : t('Save name')}
      </button>
    </div>
  );
}

function LeaveCoachLine({ coach }: { coach: ActiveCoach }) {
  const { api } = useAuth();
  const notice = useNotice();
  const refresh = useRefreshCoaching();
  const [leaving, setLeaving] = useState(false);
  const leave = useMutation({
    mutationFn: () => api.delete(`/v1/coach/relationships/${coach.relationship_id}`),
    onSuccess: async () => {
      notice.show(t('You left your coach'));
      setLeaving(false);
      await refresh();
    },
    onError: (error) => {
      setLeaving(false);
      notice.error(error);
    },
  });
  return (
    <>
      <NoticeLine
        icon={GraduationCap}
        tone="ac"
        actions={
          <button
            type="button"
            className="btn btn-secondary btn-sm"
            onClick={() => setLeaving(true)}
          >
            {t('Leave coach')}
          </button>
        }
      >
        {rich(
          'Your coach is <a>{person}</a>. They plan your workouts and can see your training details.',
          { a: (text) => <strong className="font-medium">{text}</strong> },
          { person: personLabel(coach) },
        )}
        <span className="block text-[13px] text-mu">
          {t('Your coach since {since}', { since: formatSince(coach.since) })}
        </span>
      </NoticeLine>
      <ConfirmDialog
        open={leaving}
        title={t('Leave your coach?')}
        body={t(
          'Your coach will lose access to your training data and your plan stays as it is. They will be notified.',
        )}
        confirmLabel={t('Leave coach')}
        danger
        busy={leave.isPending}
        onCancel={() => setLeaving(false)}
        onConfirm={() => leave.mutate()}
      />
    </>
  );
}

export function CoachProfileCard({ profile }: { profile: CoachProfile }) {
  return (
    <SectionCard
      title={t('Your member ID')}
      description={t('Give this ID to your coach, or share an invite link instead.')}
    >
      <div className="space-y-4">
        <CopyField label={t('Member ID')} value={formatMemberId(profile.member_id)} />
        <DisplayNameForm profile={profile} />
        {profile.coach && <LeaveCoachLine coach={profile.coach} />}
      </div>
    </SectionCard>
  );
}
