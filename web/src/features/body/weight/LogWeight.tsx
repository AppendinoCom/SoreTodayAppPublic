import { useState } from 'react';
import { todayString } from '../../../lib/format';
import { fromDisplayedWeight } from '../../../prefs/appPrefs';
import { useUnits } from '../../../stats/useStats';
import { TextField } from '../../../ui/Fields';
import { Section } from '../../../ui/Section';
import { useBodyLog } from '../useBodyLog';
import { isWeight } from '../weightText';
import { t } from '../../../text/text';

/** A weigh-in for a day; one of the same day is replaced. */
export function LogWeight() {
  const unit = useUnits().weight;
  const { logWeight } = useBodyLog();
  const [day, setDay] = useState(todayString);
  const [typed, setTyped] = useState('');
  const canSave = isWeight(typed) && day !== '' && !logWeight.isPending;
  return (
    <Section title={t('Log a weigh-in')}>
      <form
        className="grid grid-cols-2 gap-3 pt-3"
        onSubmit={(event) => {
          event.preventDefault();
          if (!canSave) return;
          logWeight.mutate(
            { day, kilograms: fromDisplayedWeight(Number(typed), unit) },
            { onSuccess: () => setTyped('') },
          );
        }}
      >
        <TextField
          label={t('Day')}
          type="date"
          value={day}
          max={todayString()}
          onChange={(event) => setDay(event.target.value)}
        />
        <TextField
          label={t('Weight ({unit})', { unit })}
          type="number"
          step="any"
          min="0"
          placeholder={unit === 'kg' ? 'e.g. 81.4' : 'e.g. 179.5'}
          value={typed}
          onChange={(event) => setTyped(event.target.value)}
        />
        <p className="self-center text-[13px] text-mu">
          {t('One a day. The same day replaces it.')}
        </p>
        <button type="submit" className="btn btn-primary justify-self-end" disabled={!canSave}>
          {logWeight.isPending ? t('Saving…') : t('Log weigh-in')}
        </button>
      </form>
    </Section>
  );
}
