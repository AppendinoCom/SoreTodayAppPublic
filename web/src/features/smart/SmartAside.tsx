import { Link } from 'react-router-dom';
import type { SmartProposal, SmartWorkout } from '../../api/types';
import { GOAL_LABEL } from '../../cardio/settings';
import { muscleWord } from '../../catalog/filterWords';
import type { PlanNames } from '../../programs/plannedName';
import { Section } from '../../ui/Section';
import { aheadText, plannedTitle, readinessText, whenText } from './smartText';
import type { Asked } from './smartWish';
import { t } from '../../text/text';

/** The app shows as many. */
const SHOWN_TARGETS = 6;

/** How fresh the trained muscles are and how much of their week is done. */
function TargetsSection({ targets }: { targets: SmartProposal['targets'] }) {
  if (targets.length === 0) return null;
  return (
    <Section title={t('Muscles')}>
      <table className="w-full border-collapse text-[13.5px]">
        <thead>
          <tr className="border-b border-line text-th text-mu">
            <th scope="col" className="py-1.5 text-left font-normal">
              {t('Muscle')}
            </th>
            <th scope="col" className="py-1.5 pl-3 text-right font-normal">
              {t('Recovered')}
            </th>
            <th scope="col" className="py-1.5 pl-3 text-right font-normal">
              {t('Sets this week')}
            </th>
          </tr>
        </thead>
        <tbody>
          {targets.slice(0, SHOWN_TARGETS).map((target) => (
            <tr key={target.muscle} className="border-b border-line last:border-b-0">
              <td className="py-2">{muscleWord(target.muscle)}</td>
              <td className="py-2 pl-3 text-right tabular-nums">{target.percent}%</td>
              <td className="py-2 pl-3 text-right tabular-nums">
                {t('{done} of {target}', {
                  done: target.weekly_sets,
                  target: target.weekly_target,
                })}
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </Section>
  );
}

/** The plans of the next days and what they changed. */
function AheadSection({
  proposal,
  names,
  asked,
  onAsk,
}: {
  proposal: SmartProposal;
  names: PlanNames;
  asked: Asked;
  onAsk: (change: Partial<Asked>) => void;
}) {
  const { ahead, today } = proposal;
  const change = aheadText(proposal, names);
  const { planAsUsual } = asked;
  return (
    <Section title={t('Coming up')}>
      <div className="space-y-2 pt-3 text-[13.5px]">
        {change && <p>{change}</p>}
        {ahead.planned.map((item) => (
          <p key={item.id} className="text-mu">
            {plannedTitle(item, names)} · {whenText(item.day, today)}
          </p>
        ))}
        {!change && ahead.planned.length === 0 && (
          <p className="text-mu">{t('Nothing planned for the next three days.')}</p>
        )}
        <p className="flex flex-wrap gap-x-4 gap-y-1">
          {(change || planAsUsual) && (
            <button
              type="button"
              className="link"
              onClick={() => onAsk({ planAsUsual: !planAsUsual })}
            >
              {planAsUsual ? t('Take my plans into account') : t('Plan as usual')}
            </button>
          )}
          <Link to="/workouts/plan" className="link">
            {t('Weekly plan')}
          </Link>
        </p>
      </div>
    </Section>
  );
}

function GoalLine({ proposal }: { proposal: SmartProposal }) {
  return (
    <p className="text-[13.5px] text-mu">
      {proposal.has_profile
        ? t('Goal: {goal}', { goal: GOAL_LABEL[proposal.goal] })
        : t('Set your goal and experience for better sessions')}{' '}
      ·{' '}
      <Link to="/profile/profile" className="link">
        {t('Training profile')}
      </Link>
    </p>
  );
}

/** What the workout goes by: Readiness, the muscles, the days ahead and the goal. */
export function SmartAside(props: {
  proposal: SmartProposal;
  workout: SmartWorkout;
  names: PlanNames;
  asked: Asked;
  onAsk: (change: Partial<Asked>) => void;
}) {
  const readiness = readinessText(props.workout);
  return (
    <>
      <TargetsSection targets={props.proposal.targets} />
      {readiness && <p className="text-[13.5px]">{readiness}</p>}
      <AheadSection {...props} />
      <GoalLine proposal={props.proposal} />
    </>
  );
}
