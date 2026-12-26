import { Bed, CalendarDays, Target } from 'lucide-react';
import { useState } from 'react';
import { Link } from 'react-router-dom';
import type { WeekPlan } from '../../api/types';
import { GOAL_LABEL } from '../../cardio/settings';
import { Section } from '../../ui/Section';
import { ChoiceRow, SettingsRow, SwitchRow } from '../../ui/SettingsKit';
import { t } from '../../text/text';

type Setup = WeekPlan['setup'];
type Goal = Setup['goal'];

export interface SetupAnswers {
  /** Null when the training profile knows them already. */
  profile: { goal: Goal; days_per_week: number } | null;
  minRestDays: number;
}

const GOALS = (['loseFat', 'generalFitness', 'buildMuscle', 'getStronger'] as const).map(
  (value) => ({ value, label: GOAL_LABEL[value] }),
);
const DAYS = ['2', '3', '4', '5', '6'].map((value) => ({ value, label: value }));

function ProfileRows({
  goal,
  days,
  onGoal,
  onDays,
}: {
  goal: Goal;
  days: string;
  onGoal: (goal: Goal) => void;
  onDays: (days: string) => void;
}) {
  return (
    <>
      <ChoiceRow
        icon={Target}
        title={t('What do you train for?')}
        long
        options={GOALS}
        value={goal}
        onChange={onGoal}
      />
      <ChoiceRow
        icon={CalendarDays}
        title={t('Lifting days a week')}
        options={DAYS}
        value={days}
        onChange={onDays}
      />
    </>
  );
}

function SetupButtons({
  isFirst,
  isBusy,
  onSave,
  onClose,
}: {
  isFirst: boolean;
  isBusy: boolean;
  onSave: () => void;
  onClose: () => void;
}) {
  return (
    <div className="mt-3 flex gap-2">
      <button
        type="button"
        className={isFirst ? 'btn btn-primary' : 'btn btn-secondary'}
        disabled={isBusy}
        onClick={onSave}
      >
        {isFirst ? t('Show my week') : t('Save')}
      </button>
      <button type="button" className="btn btn-ghost" onClick={onClose}>
        {t('Cancel')}
      </button>
    </div>
  );
}

/**
 * What the planner asks before the first week, and its settings after: the goal and the lifting
 * days only while the training profile does not know them.
 */
export function PlannerSetup({
  setup,
  isBusy,
  onSave,
  onClose,
}: {
  setup: Setup;
  isBusy: boolean;
  onSave: (answers: SetupAnswers) => void;
  onClose: () => void;
}) {
  const [goal, setGoal] = useState<Goal>(setup.goal);
  const [days, setDays] = useState(String(setup.days_per_week));
  const [rests, setRests] = useState(setup.min_rest_days > 0);
  const save = () =>
    onSave({
      profile: setup.has_profile ? null : { goal, days_per_week: Number(days) },
      // More rest days than one are kept as they are.
      minRestDays: rests ? Math.max(1, setup.min_rest_days) : 0,
    });
  return (
    <Section
      title={setup.is_done ? t('Planner settings') : t('Set up your week')}
      className="mb-6 lg:mb-8"
    >
      <div className="card card-rows mt-3 lg:mt-0">
        {setup.has_profile ? (
          <SettingsRow
            icon={Target}
            title={t('{goal}, {days, plural, other{{days} lifting days}} a week', {
              goal: GOAL_LABEL[setup.goal],
              days: setup.days_per_week,
            })}
            subtitle={t('From your training profile.')}
            trailing={
              <Link className="link text-[13px]" to="/profile">
                {t('Change')}
              </Link>
            }
          />
        ) : (
          <ProfileRows goal={goal} days={days} onGoal={setGoal} onDays={setDays} />
        )}
        <SwitchRow
          icon={Bed}
          title={t('Keep at least one rest day')}
          subtitle={t('Turn it off only if you want to train every day.')}
          checked={rests}
          onChange={setRests}
        />
      </div>
      <SetupButtons isFirst={!setup.is_done} isBusy={isBusy} onSave={save} onClose={onClose} />
    </Section>
  );
}
