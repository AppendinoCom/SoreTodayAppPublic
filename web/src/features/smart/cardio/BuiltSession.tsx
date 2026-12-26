import { activityName } from '../../../cardio/activityName';
import { useMutation, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import type { Routine } from '../../../api/types';
import { useAuth } from '../../../auth/AuthProvider';
import { SessionBuilder } from '../../../cardio/SessionBuilder';
import type { CardioActivity, CardioRequest, CardioSession } from '../../../cardio/types';
import { useSessionDraft, type SessionDraft } from '../../../cardio/useCardio';
import { StartButton } from '../../../live/start/StartButton';
import { usePreferences } from '../../../prefs/PreferencesProvider';
import { useNotice } from '../../../ui/Notice';
import { useReadinessToday } from '../../../wellness/useReadiness';
import { builtName, builtStart, firstBuild, LAST_STARTS, withBuiltStart } from './lastStart';
import type { LastStart } from './lastStart';
import { t } from '../../../text/text';

/** Saves the session as a routine of one exercise, to start again from the routines. */
function useSaveRoutine(activity: CardioActivity) {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const notice = useNotice();
  return useMutation({
    mutationFn: (session: CardioSession) =>
      api.post<Routine>('/v1/routines', {
        name: `${builtName(session)} · ${activityName(activity)}`,
        slots: [{ id: 'cardio', exercise: activity.exercise_id, ...session.sets }],
      }),
    onSuccess: async ({ name }) => {
      notice.show(t('{name} saved to routines', { name }));
      await queryClient.invalidateQueries({ queryKey: ['routines'] });
    },
    onError: (error) => notice.error(error),
  });
}

/** The session being built; once its blocks change it is the lifter's own, no template's. */
function useBuild(first: CardioRequest): SessionDraft {
  const [isOwn, setOwn] = useState(false);
  const draft = useSessionDraft(first, ({ blocks }) => setOwn(blocks !== undefined));
  const { session } = draft;
  return isOwn && session ? { ...draft, session: { ...session, template: 'custom' } } : draft;
}

/** A session built from blocks and started at once; the last one of the activity is there. */
export function BuiltSession({ activity, last }: { activity: CardioActivity; last: LastStart }) {
  const { raw, update } = usePreferences();
  const isLighter = useReadinessToday().data?.answer?.choice === 'lighter';
  const [first] = useState(() => firstBuild(last, isLighter));
  const draft = useBuild(first);
  const save = useSaveRoutine(activity);
  const session = draft.settled ? draft.session : undefined;
  const canStart = session?.can_run === true;
  return (
    <div className="pt-1">
      {isLighter && (
        <p className="mb-3 text-[13px] text-mu">
          {t(
            'Readiness is low today: Fat burn and a shorter session are picked. Any template still works.',
          )}
        </p>
      )}
      <SessionBuilder draft={draft} allowDistance={activity.has_distance} />
      <div className="mt-4 flex flex-wrap gap-2">
        {canStart ? (
          <StartButton
            request={builtStart(session, activity)}
            label={t('Start')}
            className="btn btn-secondary"
            onStart={() =>
              void update({ [LAST_STARTS]: withBuiltStart(raw[LAST_STARTS], activity.id, session) })
            }
          />
        ) : (
          <button type="button" className="btn btn-secondary" disabled>
            {t('Start')}
          </button>
        )}
        <button
          type="button"
          className="btn btn-ghost"
          disabled={!canStart || save.isPending}
          onClick={() => session && save.mutate(session)}
        >
          {t('Save as routine')}
        </button>
      </div>
    </div>
  );
}
