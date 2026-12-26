import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { Check, GraduationCap, X } from 'lucide-react';
import { useNavigate, useParams } from 'react-router-dom';
import type { CoachInviteAccepted, CoachInvitePreview } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { useNotice } from '../../ui/Notice';
import { ErrorState, PageHeader, PageLoader, SectionCard } from '../../ui/States';
import { formatMemberId, personLabel } from '../../coaching/coachingFormat';
import { coachingKeys } from '../../coaching/useCoaching';
import { rich } from '../../text/rich';
import { t } from '../../text/text';

function InviteDetails({
  data,
  busy,
  onAccept,
  onNotNow,
}: {
  data: CoachInvitePreview;
  busy: boolean;
  onAccept: () => void;
  onNotNow: () => void;
}) {
  const coachName = personLabel(data.coach);
  return (
    <SectionCard>
      <div className="flex flex-col items-center gap-4 py-2 text-center lg:items-start lg:text-left">
        <span className="grid h-14 w-14 place-items-center rounded-full bg-acl text-acd lg:hidden">
          <GraduationCap size={26} />
        </span>
        <div>
          <p className="text-lg font-semibold">{coachName}</p>
          <p className="mt-0.5 font-mono text-xs text-mu">{formatMemberId(data.coach.member_id)}</p>
        </div>
        <p className="max-w-md text-sm text-mu">
          {t(
            'If you accept, {coachName} can create workouts and plans for your calendar and see your training details. They cannot see your wellness data or delete your account, and you can leave at any time in Profile → Coaching.',
            { coachName },
          )}
        </p>
        {data.email && (
          <p className="text-xs text-mu">
            {rich(
              'This link was made for <a>{email}</a>.',
              { a: (text) => <strong>{text}</strong> },
              { email: data.email },
            )}
          </p>
        )}
        {data.already_connected ? (
          <div className="flex flex-wrap justify-center gap-2 lg:justify-start">
            <p className="w-full text-sm font-medium text-acd">{t('You are already connected.')}</p>
            <button type="button" className="btn btn-primary" onClick={onNotNow}>
              {t('Open Coaching')}
            </button>
          </div>
        ) : (
          <div className="flex flex-wrap justify-center gap-2 lg:justify-start">
            <button type="button" className="btn btn-secondary" disabled={busy} onClick={onNotNow}>
              <X size={15} /> {t('Not now')}
            </button>
            <button type="button" className="btn btn-primary" disabled={busy} onClick={onAccept}>
              <Check size={15} />{' '}
              {busy ? t('Connecting…') : t('Connect with {coachName}', { coachName })}
            </button>
          </div>
        )}
      </div>
    </SectionCard>
  );
}

export function InvitePage() {
  const { token = '' } = useParams();
  const { api } = useAuth();
  const navigate = useNavigate();
  const queryClient = useQueryClient();
  const notice = useNotice();
  const preview = useQuery({
    queryKey: ['coach-invite-preview', token],
    queryFn: () => api.post<CoachInvitePreview>('/v1/coach/invites/preview', { token }),
    retry: false,
  });
  const accept = useMutation({
    mutationFn: () => api.post<CoachInviteAccepted>('/v1/coach/invites/accept', { token }),
    onSuccess: async (result) => {
      notice.show(
        result.already_connected
          ? t('You are already connected with this coach')
          : t('Coach connected — they were notified'),
      );
      await Promise.all([
        queryClient.invalidateQueries({ queryKey: coachingKeys.profile }),
        queryClient.invalidateQueries({ queryKey: coachingKeys.relationships }),
        queryClient.invalidateQueries({ queryKey: coachingKeys.notifications }),
      ]);
      navigate('/', { replace: true });
    },
    onError: (error) => notice.error(error),
  });
  if (preview.isPending) return <PageLoader label={t('Opening your invite…')} />;
  const wrong = () => navigate(preview.data?.already_connected ? '/coaching' : '/');
  return (
    <div className="mx-auto max-w-lg lg:mx-0">
      <PageHeader
        eyebrow={t('Coaching invite')}
        title={preview.isError ? t('This invite cannot be used') : t('Your coach invited you')}
        subtitle={
          preview.isError
            ? undefined
            : t('Confirm the link to let them prepare your plan and follow your training.')
        }
      />
      {preview.isError ? (
        <>
          <ErrorState error={preview.error} />
          <button type="button" className="btn btn-secondary mt-4" onClick={() => navigate('/')}>
            {t('Go to Today')}
          </button>
        </>
      ) : (
        <InviteDetails
          data={preview.data}
          busy={accept.isPending}
          onAccept={() => accept.mutate()}
          onNotNow={wrong}
        />
      )}
    </div>
  );
}
