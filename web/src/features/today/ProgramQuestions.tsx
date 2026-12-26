import { useQuery } from '@tanstack/react-query';
import type { TodayPlan, WeekPlan } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { startOfWeek, todayString } from '../../lib/format';
import { DayProposal } from '../../programs/DayProposal';
import { LeftoverQuestion } from './LeftoverQuestion';

/** What the program asks before the day: a week left behind, a day an activity wants moved. */
export function ProgramQuestions({ program }: { program: TodayPlan['program'] }) {
  if (!program) return null;
  return (
    <>
      <LeftoverQuestion program={program} />
      <TodayProposal />
    </>
  );
}

/** The proposal about today's day of the program, or about the one that would come here. */
function TodayProposal() {
  const { api } = useAuth();
  const today = todayString();
  const day = startOfWeek(today);
  const week = useQuery({
    queryKey: ['week-plan', day, today],
    queryFn: () => api.get<WeekPlan>('/v1/week-plan', { day, today }),
  });
  const proposal = week.data?.proposals.find(
    ({ day: about, with: other }) => about === today || other?.day === today,
  );
  if (!proposal) return null;
  return (
    <DayProposal
      proposal={proposal}
      today={today}
      ruled
      className="max-lg:border-0 max-lg:pb-0 lg:mb-6"
    />
  );
}
