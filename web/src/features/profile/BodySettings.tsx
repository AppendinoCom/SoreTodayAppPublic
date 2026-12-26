import { useNavigate } from 'react-router-dom';
import { Calendar, HeartPulse, Scale, Target } from 'lucide-react';
import { KEY, fromDisplayedWeight, type WeightUnit } from '../../prefs/appPrefs';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { SettingsGroup, SettingsRow } from '../../ui/SettingsKit';
import { NumberSettingRow } from './ProfileSettingRows';
import { t } from '../../text/text';

function displayGoal(kg: number | null, unit: WeightUnit): number | null {
  if (kg === null) return null;
  return unit === 'kg' ? kg : Math.round(kg * 2.20462 * 10) / 10;
}

export function BodySettings() {
  const navigate = useNavigate();
  const { prefs, update } = usePreferences();
  const goal = displayGoal(prefs.bodyWeightGoal, prefs.weightUnit);
  return (
    <SettingsGroup label={t('Body')}>
      <NumberSettingRow
        icon={Calendar}
        tone="ac"
        title={t('Birth year')}
        subtitle={t('Used for heart-rate zones and biological age')}
        value={prefs.birthYear}
        min={1900}
        max={2100}
        onSave={(value) => void update({ [KEY.birthYear]: value })}
      />
      <NumberSettingRow
        icon={Target}
        tone="gr"
        title={t('Body weight goal')}
        subtitle={t('The weight you work toward on the phone')}
        value={goal}
        min={1}
        max={1000}
        step={0.1}
        suffix={prefs.weightUnit}
        onSave={(value) =>
          void update({
            [KEY.bodyWeightGoal]:
              value === null ? null : fromDisplayedWeight(value, prefs.weightUnit),
          })
        }
      />
      <NumberSettingRow
        icon={HeartPulse}
        tone="rd"
        title={t('Maximum heart rate')}
        subtitle={t('Empty estimates it from your birth year')}
        value={prefs.maxHeartRate}
        min={100}
        max={240}
        suffix={t('bpm')}
        onSave={(value) => void update({ [KEY.maxHeartRate]: value })}
      />
      <SettingsRow
        icon={Scale}
        tone="pu"
        title={t('Body weight & measurements')}
        subtitle={t('Weigh-ins and measurements, on the Body page')}
        onClick={() => navigate('/body')}
      />
    </SettingsGroup>
  );
}
