import type { LucideIcon } from 'lucide-react';
import {
  Activity,
  BedDouble,
  Bolt,
  Brain,
  Check,
  Dumbbell,
  Gauge,
  HeartPulse,
  Moon,
  SlidersHorizontal,
  SquareActivity,
  Sun,
} from 'lucide-react';
import { formatMinutes } from '../../lib/format';
import { KEY, type AppPrefsWeb, type ReadinessApplies } from '../../prefs/appPrefs';
import { usePreferences } from '../../prefs/PreferencesProvider';
import {
  ChoiceRow,
  Dimmed,
  ROW,
  RowText,
  SettingsGroup,
  SettingsRow,
  SwitchRow,
} from '../../ui/SettingsKit';
import { t } from '../../text/text';

const SLEEP_GOALS = Array.from({ length: 17 }, (_, index) => {
  const minutes = 360 + index * 15;
  const hours = Math.floor(minutes / 60);
  const rest = minutes % 60;
  return {
    value: String(minutes),
    label:
      rest === 0
        ? t('{hours} h', { hours })
        : t('{hours} h {minutes} min', { hours, minutes: rest }),
  };
});

interface ToggleSpec {
  prefKey: string;
  icon: LucideIcon;
  title: string;
  subtitle: string;
  checked: (prefs: AppPrefsWeb) => boolean;
  only?: 'workouts' | 'wellness';
}

const TODAY_TOGGLES: ToggleSpec[] = [
  {
    prefKey: KEY.readinessOnToday,
    icon: Bolt,
    title: t('Readiness on Today'),
    subtitle: t('Shows the Readiness card on Today'),
    checked: (p) => p.readinessOnToday,
    only: 'workouts',
  },
  {
    prefKey: KEY.sorenessOnToday,
    icon: Dumbbell,
    title: t('Soreness'),
    subtitle: t('Shows the check-in soreness line on Today'),
    checked: (p) => p.sorenessOnToday,
  },
  {
    prefKey: KEY.tonightShown,
    icon: Moon,
    title: t('Tonight'),
    subtitle: t('Bedtime and sleep debt card'),
    checked: (p) => p.tonightShown,
    only: 'wellness',
  },
  {
    prefKey: KEY.activityShown,
    icon: Activity,
    title: t('Activity today'),
    subtitle: t('Steps, active energy and strain card'),
    checked: (p) => p.activityShown,
    only: 'wellness',
  },
];

const TAB_TOGGLES: ToggleSpec[] = [
  {
    prefKey: KEY.checkInShown,
    icon: Check,
    title: t('Check-in'),
    subtitle: t('Answers of the check-in and stress line'),
    checked: (p) => p.checkInShown,
  },
  {
    prefKey: KEY.scores,
    icon: Gauge,
    title: t('Sleep and Readiness scores'),
    subtitle: t('Off hides both scores; Strain and load stay'),
    checked: (p) => p.scores,
  },
  {
    prefKey: KEY.sleepShown,
    icon: BedDouble,
    title: t('Sleep'),
    subtitle: t('Sleep card with stages and bedtime'),
    checked: (p) => p.sleepShown,
  },
  {
    prefKey: KEY.biomarkersShown,
    icon: HeartPulse,
    title: t('Biomarkers'),
    subtitle: t('HRV, heart rate, breathing, SpO₂, steps and energy'),
    checked: (p) => p.biomarkersShown,
  },
  {
    prefKey: KEY.trainingLoadShown,
    icon: SquareActivity,
    title: t('Training load'),
    subtitle: t('Shown when you have logged or imported activity'),
    checked: (p) => p.trainingLoadShown,
  },
  {
    prefKey: KEY.energyShown,
    icon: Sun,
    title: t('Energy'),
    subtitle: t('Energy estimate card when available'),
    checked: (p) => p.energyShown,
  },
  {
    prefKey: KEY.biologicalAgeShown,
    icon: Brain,
    title: t('Biological age'),
    subtitle: t('Biological age card and page'),
    checked: (p) => p.biologicalAgeShown,
  },
  {
    prefKey: KEY.muscleRecoveryShown,
    icon: Dumbbell,
    title: t('Muscle recovery'),
    subtitle: t('Shown when you have logged or imported activity'),
    checked: (p) => p.muscleRecoveryShown,
  },
];

function WellnessMasterRow() {
  const { prefs, update } = usePreferences();
  return prefs.focus === 'wellness' ? (
    <SettingsGroup label={t('Wellness')}>
      <SettingsRow
        icon={Gauge}
        tone="ac"
        title={t("Wellness is this app's focus")}
        subtitle={t('App focus in Account changes it')}
      />
    </SettingsGroup>
  ) : (
    <SettingsGroup label={t('Wellness')}>
      <SwitchRow
        icon={Gauge}
        tone="ac"
        title={t('Wellness')}
        subtitle={
          prefs.wellnessEnabled
            ? t('Sleep, Readiness and the check-in are shown')
            : t('Nothing is shown; stored wellness data stays')
        }
        checked={prefs.wellnessEnabled}
        onChange={(value) => void update({ [KEY.wellnessEnabled]: value })}
      />
    </SettingsGroup>
  );
}

function ToggleList({ specs, prefs }: { specs: ToggleSpec[]; prefs: AppPrefsWeb }) {
  const { update } = usePreferences();
  return (
    <>
      {specs.map((spec) => {
        const Icon = spec.icon;
        return (
          <SwitchRow
            key={spec.prefKey}
            icon={Icon}
            tone="ac"
            title={spec.title}
            subtitle={spec.subtitle}
            checked={spec.checked(prefs)}
            onChange={(value) => void update({ [spec.prefKey]: value })}
          />
        );
      })}
    </>
  );
}

function CheckInGroup() {
  const { prefs, update } = usePreferences();
  return (
    <SettingsGroup label={t('Check-in')}>
      <SwitchRow
        icon={Check}
        tone="ac"
        title={t('Daily check-in')}
        subtitle={t('Morning soreness, rested and stress; works without a watch')}
        checked={prefs.dailyCheckIn}
        onChange={(value) => void update({ [KEY.dailyCheckIn]: value })}
      />
    </SettingsGroup>
  );
}

function WellnessTrainingGroup() {
  const { prefs, update } = usePreferences();
  return (
    <SettingsGroup label={t('Training')}>
      <SwitchRow
        icon={SlidersHorizontal}
        tone="ac"
        title={t('Readiness adjusts suggestions')}
        subtitle={t('Offers a lighter day or holds weights on low Readiness')}
        checked={prefs.readinessAdjusts}
        onChange={(value) => void update({ [KEY.readinessAdjusts]: value })}
      />
      <Dimmed rows when={!prefs.readinessAdjusts}>
        <ChoiceRow<ReadinessApplies>
          icon={Check}
          tone="ac"
          title={t('Apply changes')}
          hint={
            prefs.readinessApplies === 'auto'
              ? t('Applied when the day’s first workout starts, at full confidence only.')
              : t('Readiness asks each day before changing a workout.')
          }
          options={[
            { value: 'ask', label: t('Ask each day') },
            { value: 'auto', label: t('On its own') },
          ]}
          value={prefs.readinessApplies}
          onChange={(value) => void update({ [KEY.readinessApplies]: value })}
        />
      </Dimmed>
    </SettingsGroup>
  );
}

function WellnessSleepGroup() {
  const { prefs, update } = usePreferences();
  const options = SLEEP_GOALS.some((option) => option.value === String(prefs.sleepGoalMinutes))
    ? SLEEP_GOALS
    : [
        ...SLEEP_GOALS,
        { value: String(prefs.sleepGoalMinutes), label: formatMinutes(prefs.sleepGoalMinutes) },
      ];
  return (
    <SettingsGroup label={t('Sleep')}>
      <div className={ROW}>
        <RowText
          icon={BedDouble}
          tone="pu"
          title={t('Sleep goal')}
          subtitle={t('Sleep needed and your bedtime each evening')}
        />
        <select
          className="field w-32 shrink-0 py-1.5 text-sm"
          value={String(prefs.sleepGoalMinutes)}
          onChange={(event) => void update({ [KEY.sleepGoalMinutes]: Number(event.target.value) })}
        >
          {options.map((option) => (
            <option key={option.value} value={option.value}>
              {option.label}
            </option>
          ))}
        </select>
      </div>
    </SettingsGroup>
  );
}

export function WellnessSettings() {
  const { prefs } = usePreferences();
  const today = TODAY_TOGGLES.filter((spec) => !spec.only || spec.only === prefs.focus);
  return (
    <>
      <WellnessMasterRow />
      <CheckInGroup />
      <Dimmed when={!prefs.wellnessActive}>
        <SettingsGroup label={t('On Today')}>
          <ToggleList specs={today} prefs={prefs} />
        </SettingsGroup>
        {prefs.focus === 'workouts' && <WellnessTrainingGroup />}
        <SettingsGroup label={t('On the Wellness tab')}>
          <ToggleList specs={TAB_TOGGLES} prefs={prefs} />
        </SettingsGroup>
        <WellnessSleepGroup />
      </Dimmed>
    </>
  );
}
