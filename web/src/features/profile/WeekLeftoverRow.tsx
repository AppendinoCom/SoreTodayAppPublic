import { CalendarClock } from 'lucide-react';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { ChoiceRow } from '../../ui/SettingsKit';
import { LEFTOVER_KEYS, leftoverBehaviorOf, type LeftoverBehavior } from '../../programs/runSkips';
import { t } from '../../text/text';

const HINT: Record<LeftoverBehavior, string> = {
  ask: t('Today asks whether to do the days left or start the next week.'),
  carry_on: t('Carry on where you left off: the days left come first, whatever the calendar says.'),
  next_week: t('Start the next week: the days left are skipped once a new week begins.'),
};

/** What happens when a program week ends with days left (ADR 0007), as in the app. */
export function WeekLeftoverRow() {
  const { raw, update } = usePreferences();
  const value = leftoverBehaviorOf(raw[LEFTOVER_KEYS.behavior]);
  return (
    <ChoiceRow<LeftoverBehavior>
      icon={CalendarClock}
      tone="pu"
      title={t('When a week ends with days left')}
      hint={HINT[value]}
      options={[
        { value: 'ask', label: t('Ask me') },
        { value: 'carry_on', label: t('Carry on') },
        { value: 'next_week', label: t('Next week') },
      ]}
      value={value}
      onChange={(next) => void update({ [LEFTOVER_KEYS.behavior]: next })}
    />
  );
}
