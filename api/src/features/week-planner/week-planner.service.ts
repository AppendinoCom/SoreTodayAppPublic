import type { UserTransaction } from '../../db/user-scope.js';
import { acceptProposal, changeWeek, type WeekChangeContext } from './week-changes.js';
import { answerProposal } from './day-proposals.js';
import { readWeek, type WeekPlannerDeps } from './week-facts.js';
import type { ProposalAnswer, WeekChange, WeekPlanView } from './week-planner.schemas.js';
import { weekView } from './week-view.js';

export interface WeekPlannerService {
  /** The week of `day`, planned, as done and what is ahead of it. */
  get(
    userId: string,
    at: { day?: string | undefined; today?: string | undefined },
  ): Promise<WeekPlanView>;
  /** Keeps the planner's proposal from today on; an accepted week is planned again. */
  accept(userId: string, today: string | undefined): Promise<WeekPlanView>;
  /** Changes this week; a changed proposal is accepted by it. */
  change(userId: string, change: WeekChange, today: string | undefined): Promise<WeekPlanView>;
  /** Answers what an activity that matters asked of a program day. */
  answer(userId: string, answer: ProposalAnswer): Promise<WeekPlanView>;
}

export function createWeekPlannerService(deps: WeekPlannerDeps): WeekPlannerService {
  const { scope, store, newId } = deps;
  /** Changes this week and answers with it as it stands after. */
  const changing = (
    userId: string,
    today: string | undefined,
    write: (context: WeekChangeContext) => Promise<void>,
  ): Promise<WeekPlanView> =>
    scope(userId, async (trx: UserTransaction) => {
      const facts = await readWeek(deps, trx, { today });
      await write({ trx, userId, facts, store, newId });
      return weekView(await readWeek(deps, trx, { today }), false);
    });
  return {
    async get(userId, at) {
      const isManaged = await deps.isManaged(userId);
      return scope(userId, async (trx) => weekView(await readWeek(deps, trx, at), isManaged));
    },
    accept: (userId, today) => changing(userId, today, acceptProposal),
    change: (userId, change, today) =>
      changing(userId, today, (context) => changeWeek(context, change)),
    answer: (userId, answer) =>
      changing(userId, answer.today, (context) => answerProposal(context, deps.moves, answer)),
  };
}
