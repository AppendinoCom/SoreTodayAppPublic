import { useState } from 'react';
import type { BodyWeightTrend } from '../../../api/types';
import { formatWeightOf, fromDisplayedWeight, KEY } from '../../../prefs/appPrefs';
import { usePreferences } from '../../../prefs/PreferencesProvider';
import { shownWeight } from '../../../stats/metrics';
import { useUnits } from '../../../stats/useStats';
import { TextField } from '../../../ui/Fields';
import { Section } from '../../../ui/Section';
import { useBodyLog } from '../useBodyLog';
import { goalText, isWeight } from '../weightText';
import { t } from '../../../text/text';

/** The goal weight, the same as in the settings and the app, and how far it is. */
export function GoalSection({ goal }: { goal: BodyWeightTrend['goal'] }) {
  const unit = useUnits().weight;
  const [isOpen, setOpen] = useState(false);
  return (
    <Section
      title={t('Goal')}
      actions={
        !isOpen && (
          <button type="button" className="link text-[13px]" onClick={() => setOpen(true)}>
            {goal === null ? t('Set a goal') : t('Change')}
          </button>
        )
      }
    >
      {isOpen ? (
        <GoalForm goal={goal} onDone={() => setOpen(false)} />
      ) : (
        <p className="py-2.5 text-sm">
          {goal === null ? (
            <span className="text-mu">{t('No goal weight.')}</span>
          ) : (
            <>
              <span className="font-medium">{formatWeightOf(goal.goal, unit)}</span>
              <span className="text-mu">, {goalText(goal, unit)}</span>
            </>
          )}
        </p>
      )}
    </Section>
  );
}

function GoalForm({ goal, onDone }: { goal: BodyWeightTrend['goal']; onDone: () => void }) {
  const unit = useUnits().weight;
  const { update } = usePreferences();
  const { refresh } = useBodyLog();
  const [typed, setTyped] = useState(
    goal ? String(Math.round(shownWeight(goal.goal, unit) * 10) / 10) : '',
  );
  const save = async (kilograms: number | null) => {
    await update({ [KEY.bodyWeightGoal]: kilograms });
    await refresh();
    onDone();
  };
  return (
    <form
      className="space-y-3 pt-3"
      onSubmit={(event) => {
        event.preventDefault();
        if (isWeight(typed)) void save(fromDisplayedWeight(Number(typed), unit));
      }}
    >
      <TextField
        label={t('Goal weight ({unit})', { unit })}
        type="number"
        step="any"
        min="0"
        autoFocus
        value={typed}
        onChange={(event) => setTyped(event.target.value)}
      />
      <div className="flex gap-2">
        <button type="submit" className="btn btn-secondary" disabled={!isWeight(typed)}>
          {t('Save')}
        </button>
        <button type="button" className="btn btn-ghost" onClick={onDone}>
          {t('Cancel')}
        </button>
        {goal !== null && (
          <button
            type="button"
            className="btn btn-ghost ml-auto text-mu"
            onClick={() => void save(null)}
          >
            {t('Remove goal')}
          </button>
        )}
      </div>
    </form>
  );
}
