import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { Pencil, Target } from 'lucide-react';
import { useState } from 'react';
import type { TrainingProfile } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { formatUpdated } from '../../lib/format';
import { useNotice } from '../../ui/Notice';
import { EmptyState, ErrorState, SectionCard, Spinner } from '../../ui/States';
import { ProfileForm } from './ProfileForm';
import {
  GOALS,
  LEVELS,
  RIR,
  SPLITS,
  VARIETY,
  bodyOf,
  formOf,
  labelOf,
  profileIsEmpty,
  type FormState,
} from './profileOptions';
import { t } from '../../text/text';

function ViewRow({ label, value }: { label: string; value: string }) {
  return (
    <div className="rounded-2xl bg-seg/60 px-3 py-2 lg:flex lg:items-baseline lg:justify-between lg:gap-4 lg:rounded-none lg:border-b lg:border-line lg:bg-transparent lg:px-0 lg:py-2.5">
      <dt className="text-xs text-mu lg:text-[13.5px] lg:font-medium lg:text-tx">{label}</dt>
      <dd className="mt-0.5 text-sm font-medium lg:mt-0 lg:text-[13.5px] lg:font-normal lg:text-mu">
        {value}
      </dd>
    </div>
  );
}

function ProfileView({ profile }: { profile: TrainingProfile }) {
  if (profileIsEmpty(profile)) {
    return (
      <EmptyState
        icon={<Target />}
        title={t('No training profile yet')}
        body={t('Set your goal, schedule and session length so Smart workouts fit you.')}
      />
    );
  }
  return (
    <dl className="grid gap-2 sm:grid-cols-2 lg:-mt-3 lg:block">
      <ViewRow label={t('Goal')} value={labelOf(GOALS, profile.goal)} />
      <ViewRow label={t('Experience')} value={labelOf(LEVELS, profile.level)} />
      <ViewRow
        label={t('Days per week')}
        value={profile.days_per_week === null ? t('Not set') : String(profile.days_per_week)}
      />
      <ViewRow
        label={t('Session length')}
        value={
          profile.session_minutes === null
            ? t('Not set')
            : t('{minutes} min', { minutes: profile.session_minutes })
        }
      />
      <ViewRow label={t('Split')} value={labelOf(SPLITS, profile.split)} />
      <ViewRow
        label={t('RIR targets')}
        value={labelOf(RIR, profile.prescribe_rir === null ? null : String(profile.prescribe_rir))}
      />
      <ViewRow label={t('Variety')} value={labelOf(VARIETY, profile.variety)} />
    </dl>
  );
}

function useProfileSave(onSaved: () => void) {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const notice = useNotice();
  return useMutation({
    mutationFn: (body: Record<string, unknown>) =>
      api.patch<TrainingProfile>('/v1/training-profile', body),
    onSuccess: async (profile) => {
      queryClient.setQueryData(['training-profile'], profile);
      notice.show(t('Training profile saved'));
      onSaved();
      await queryClient.invalidateQueries({ queryKey: ['sync-overview'] });
    },
    onError: (error) => notice.error(error),
  });
}

export function ProfileCard() {
  const { api } = useAuth();
  const [form, setForm] = useState<FormState | null>(null);
  const profileQuery = useQuery({
    queryKey: ['training-profile'],
    queryFn: () => api.get<TrainingProfile>('/v1/training-profile'),
  });
  const save = useProfileSave(() => setForm(null));

  if (profileQuery.isPending) {
    return (
      <SectionCard title={t('Training profile')}>
        <div className="flex items-center gap-2 py-4 text-sm text-mu">
          <Spinner /> {t('Loading profile…')}
        </div>
      </SectionCard>
    );
  }
  if (profileQuery.isError)
    return <ErrorState error={profileQuery.error} onRetry={() => void profileQuery.refetch()} />;
  const profile = profileQuery.data;
  return (
    <SectionCard
      title={t('Training profile')}
      description={
        profile.updated_at
          ? t('Updated {date}', { date: formatUpdated(profile.updated_at) })
          : t('What Smart workouts build around')
      }
      actions={
        form === null && (
          <button
            type="button"
            className="btn btn-secondary btn-sm"
            onClick={() => setForm(formOf(profile))}
          >
            <Pencil size={14} /> {t('Edit profile')}
          </button>
        )
      }
    >
      {form ? (
        <ProfileForm
          initial={form}
          saving={save.isPending}
          onCancel={() => setForm(null)}
          onSubmit={(next) => save.mutate(bodyOf(next))}
        />
      ) : (
        <ProfileView profile={profile} />
      )}
    </SectionCard>
  );
}
