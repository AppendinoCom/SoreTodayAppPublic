import { activityOf, withDocument, type PlanItem } from '../../engine/week-planner/item.js';
import {
  proposalKey,
  proposalsFor,
  type ProgramProposal,
  type ProgramSlot,
} from '../../engine/week-planner/proposals.js';
import { canSwapDays } from '../../engine/week-planner/edits.js';
import { loadOfSlots } from '../../engine/week-planner/strength-load.js';
import { ApiError } from '../../plugins/api-error.js';
import { changeWeek, type WeekChangeContext } from './week-changes.js';
import { scheduledDays, type ProgramDayMoves, type WeekFacts } from './week-facts.js';
import { isAccepted } from './week-plan.js';
import type { ProposalAnswer, WeekPlanView } from './week-planner.schemas.js';

/** What an activity that matters asks of the program days near it, and the lifter's answer. */

/** The days of the program this week, on the days its moves put them. */
function slotsOf({ lifting: { run }, infoOf }: WeekFacts): ProgramSlot[] {
  if (run === null) return [];
  const musclesOf = (id: string) => infoOf(id)?.primaryMuscles ?? [];
  return scheduledDays(run).flatMap(([day, position]) => {
    const plan = run.dayOf(position);
    if (plan === null) return [];
    const load = loadOfSlots(plan.slots, musclesOf);
    const { dayId } = position;
    return [{ day, dayId, title: plan.name, load, isTrained: run.isTrained(position) }];
  });
}

const proposalsOf = (facts: WeekFacts): ProgramProposal[] =>
  proposalsFor({ today: facts.today, slots: slotsOf(facts), activities: facts.activities });

export const proposalsView = (facts: WeekFacts): WeekPlanView['proposals'] =>
  proposalsOf(facts).map(({ kind, slot, part, swapWith, other, share, activity }) => ({
    day: slot.day,
    title: slot.title,
    kind,
    part,
    with: swapWith === null ? null : { day: swapWith, title: other?.title ?? null },
    fewer_sets_percent: kind === 'taper' ? Math.round((1 - share) * 100) : null,
    activity,
  }));

/** The activity with its answer about a day; null forgets it. */
export function answered(activity: PlanItem, day: string, answer: string | null): PlanItem {
  const key = proposalKey(day);
  const own = activity.document['activity'] as Record<string, unknown>;
  const given = Object.entries((own['proposals'] ?? {}) as Record<string, unknown>);
  const answers = [
    ...given.filter(([other]) => other !== key),
    ...(answer === null ? [] : [[key, answer] as const]),
  ];
  const plan = Object.entries(own).filter(([field]) => field !== 'proposals');
  return withDocument(activity, {
    activity: {
      ...Object.fromEntries(plan),
      ...(answers.length > 0 && { proposals: Object.fromEntries(answers) }),
    },
  });
}

/** The items of an accepted week go with the program day. */
async function tradeItems(context: WeekChangeContext, day: string, other: string): Promise<void> {
  if (isAccepted(context.facts) && canSwapDays(day, other, context.facts.today))
    await changeWeek(context, { type: 'swap', day, with: other });
}

async function takeBack(
  context: WeekChangeContext,
  moves: ProgramDayMoves,
  day: string,
  given: string | undefined,
): Promise<void> {
  if (given === undefined) throw notFound();
  if (given === 'applied')
    throw new ApiError(409, 'already_applied', 'The workout of the day was started lighter');
  if (given !== 'swapped') return;
  const other = await moves.takeBack(context.trx, context.userId, day);
  if (other !== null) await tradeItems(context, day, other);
}

const notFound = () =>
  new ApiError(404, 'proposal_not_found', 'There is no such proposal about the day any more');

/** Moves the program day of a swap; the answer to keep. */
async function accept(
  context: WeekChangeContext,
  moves: ProgramDayMoves,
  { slot: { day }, swapWith }: ProgramProposal,
): Promise<string> {
  if (swapWith === null) return 'lighter';
  const { trx, userId, facts } = context;
  await moves.add(trx, userId, { from: day, to: swapWith, today: facts.today });
  await tradeItems(context, day, swapWith);
  return 'swapped';
}

/**
 * Takes a proposal, declines it for good or takes the answer back (the app's `ProposalActions`).
 * The answer is written last: the activity stays on its day when its day trades what it holds.
 */
export async function answerProposal(
  context: WeekChangeContext,
  moves: ProgramDayMoves,
  { activity_id, day, answer }: ProposalAnswer,
): Promise<void> {
  const { trx, userId, facts, store } = context;
  const activity = facts.activities.find(({ id }) => id === activity_id);
  if (activity === undefined) throw notFound();
  const keep = (given: string | null) => store.save(trx, userId, answered(activity, day, given));
  if (answer === 'undo') {
    await takeBack(context, moves, day, activityOf(activity)?.answers.get(proposalKey(day)));
    return keep(null);
  }
  const proposal = proposalsOf(facts).find(
    (offered) => offered.activity.id === activity_id && offered.slot.day === day,
  );
  if (proposal === undefined) throw notFound();
  await keep(answer === 'decline' ? 'declined' : await accept(context, moves, proposal));
}
