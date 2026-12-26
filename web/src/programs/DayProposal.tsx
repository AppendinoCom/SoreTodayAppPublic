import { useMutation, useQueryClient } from '@tanstack/react-query';
import { ArrowLeftRight } from 'lucide-react';
import type { WeekPlan, WeekPlanProposal } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { useCardioCatalogue } from '../cardio/useCardio';
import { useNotice } from '../ui/Notice';
import { NoticeLine } from '../ui/NoticeLine';
import { refreshPlan } from './planKeys';
import { proposalText } from './proposalText';
import { t } from '../text/text';

/** Answering a proposal about a program day; taking it can be undone from the notice. */
function useProposalAnswer({ activity, day }: WeekPlanProposal, today: string) {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const notice = useNotice();
  const answer = useMutation({
    mutationFn: (given: 'accept' | 'decline' | 'undo') =>
      api.post<WeekPlan>('/v1/week-plan/proposals', {
        today,
        activity_id: activity.id,
        day,
        answer: given,
      }),
    onSuccess: (_, given) => {
      if (given === 'accept')
        notice.show(t('Suggestion applied. Your program keeps its own schedule.'), 'success', {
          label: t('Undo'),
          onClick: () => answer.mutate('undo'),
        });
    },
    onError: notice.error,
    onSettled: () => refreshPlan(queryClient),
  });
  return answer;
}

/**
 * What an activity that matters asks of a day of the program: one sentence, to take or to decline
 * for good. Nothing moves until the lifter accepts.
 */
export function DayProposal({
  proposal,
  today,
  className,
  ruled = false,
}: {
  proposal: WeekPlanProposal;
  today: string;
  className?: string;
  ruled?: boolean;
}) {
  const catalogue = useCardioCatalogue();
  const answer = useProposalAnswer(proposal, today);
  const button = (label: string, look: string, given: 'accept' | 'decline') => (
    <button
      type="button"
      className={`btn btn-sm ${look}`}
      disabled={answer.isPending}
      onClick={() => answer.mutate(given)}
    >
      {label}
    </button>
  );
  return (
    <NoticeLine
      icon={ArrowLeftRight}
      ruled={ruled}
      className={className}
      data-testid="day-proposal"
      actions={
        <>
          {button(t('No thanks'), 'btn-ghost', 'decline')}
          {button(t('Accept'), 'btn-secondary', 'accept')}
        </>
      }
    >
      {proposalText(proposal, today, catalogue.data)}
    </NoticeLine>
  );
}
