import {
  Activity,
  Calculator,
  CalendarRange,
  Dumbbell,
  HeartPulse,
  Layers,
  Scale,
  Timer,
  TrendingUp,
  Volume2,
} from 'lucide-react';
import { useEffect, useState } from 'react';
import type { JsonValue } from '../../api/types';
import { formatNumber } from '../../lib/format';
import { turnTimerSound, useTimerBeep } from '../../live/rest/timerSound';
import { KEY, DEFAULT_PLATES, type PlatesConfig, type WeightUnit } from '../../prefs/appPrefs';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { ChoiceRow, Dimmed, SettingsGroup, SettingsRow, SwitchRow } from '../../ui/SettingsKit';
import { formatWeightOf } from '../../prefs/appPrefs';
import { WeekLeftoverRow } from './WeekLeftoverRow';
import { t } from '../../text/text';

const STEP_LABELS: Record<WeightUnit, Array<{ value: string; label: string }>> = {
  kg: [
    { value: 'usual', label: t('Usual') },
    { value: 'fine', label: `${formatNumber(0.5)} kg` },
    { value: 'whole', label: `${formatNumber(1)} kg` },
    { value: 'coarse', label: `${formatNumber(2.5)} kg` },
  ],
  lb: [
    { value: 'usual', label: t('Usual') },
    { value: 'fine', label: `${formatNumber(1)} lb` },
    { value: 'whole', label: `${formatNumber(2.5)} lb` },
    { value: 'coarse', label: `${formatNumber(5)} lb` },
  ],
};

function WorkoutUnitExtras() {
  const { prefs, update } = usePreferences();
  return (
    <>
      <ChoiceRow
        icon={TrendingUp}
        tone="am"
        title={t('Suggested weight step')}
        hint={t('Only suggestions (tips, warm-ups, progression); you can always type any weight.')}
        options={STEP_LABELS[prefs.weightUnit]}
        value={prefs.weightStep}
        onChange={(value) => void update({ [KEY.weightStep]: value })}
      />
      <SwitchRow
        icon={HeartPulse}
        tone="rd"
        title={t('Track effort')}
        subtitle={
          prefs.trackEffort
            ? t('RIR targets are asked for and shown')
            : t('Effort is hidden; logged values stay')
        }
        checked={prefs.trackEffort}
        onChange={(value) => void update({ [KEY.trackEffort]: value })}
      />
      {prefs.trackEffort && (
        <ChoiceRow
          icon={Timer}
          tone="rd"
          title={t('Effort scale')}
          hint={t('Effort is always stored as RIR; RPE is 10 − RIR.')}
          options={[
            { value: 'rir', label: 'RIR' },
            { value: 'rpe', label: 'RPE' },
          ]}
          value={prefs.effortScale}
          onChange={(value) => void update({ [KEY.effortScale]: value })}
        />
      )}
    </>
  );
}

export function UnitsSection() {
  const { prefs, update } = usePreferences();
  const workouts = prefs.focus === 'workouts';
  return (
    <SettingsGroup label={t('Units')}>
      <ChoiceRow
        icon={Scale}
        tone="am"
        title={t('Weight unit')}
        hint={t(
          'Weights are always stored in kilograms; this changes how they are shown and typed.',
        )}
        options={[
          { value: 'kg', label: t('Kilograms') },
          { value: 'lb', label: t('Pounds') },
        ]}
        value={prefs.weightUnit}
        onChange={(value) => void update({ [KEY.weightUnit]: value })}
      />
      <ChoiceRow
        icon={Activity}
        tone="gr"
        title={t('Distance unit')}
        options={[
          { value: 'km', label: t('Kilometres') },
          { value: 'mi', label: t('Miles') },
        ]}
        value={prefs.distanceUnit}
        onChange={(value) => void update({ [KEY.distanceUnit]: value })}
      />
      {workouts && <WorkoutUnitExtras />}
    </SettingsGroup>
  );
}

export function WorkoutSection() {
  const { prefs, update } = usePreferences();
  const hasSound = useTimerBeep(prefs.timerBeep) !== 'off';
  return (
    <SettingsGroup label={t('Workouts')}>
      <SwitchRow
        icon={Layers}
        tone="gr"
        title={t('Extra sets')}
        subtitle={t('Lets you add working sets beyond the plan during a workout')}
        checked={prefs.allowExtraSets}
        onChange={(value) => void update({ [KEY.allowExtraSets]: value })}
      />
      <SwitchRow
        icon={TrendingUp}
        tone="am"
        title={t('Progress tips')}
        subtitle={t('Shows weight and rep tips from your history')}
        checked={prefs.showProgressTips}
        onChange={(value) => void update({ [KEY.showProgressTips]: value })}
      />
      <SwitchRow
        icon={Volume2}
        tone="bl"
        title={t('Timer sound in this browser')}
        subtitle={t('Rest and cardio timers. Your phone keeps its own setting')}
        checked={hasSound}
        onChange={turnTimerSound}
      />
      <SwitchRow
        icon={CalendarRange}
        tone="pu"
        title={t('Week schedule')}
        subtitle={t("Shows the program's weekly schedule next to a week's days")}
        checked={prefs.showSchedule}
        onChange={(value) => void update({ [KEY.showSchedule]: value })}
      />
      <WeekLeftoverRow />
    </SettingsGroup>
  );
}

function displayWeight(kg: number, unit: WeightUnit): number {
  return unit === 'kg' ? kg : Math.round(kg * 2.20462 * 10) / 10;
}

function toKg(value: number, unit: WeightUnit): number {
  return unit === 'kg' ? value : Math.round((value / 2.20462) * 1000) / 1000;
}

function PlateField({
  label,
  value,
  onChange,
  onBlur,
  placeholder,
}: {
  label: string;
  value: string;
  onChange: (value: string) => void;
  onBlur: () => void;
  placeholder?: string | undefined;
}) {
  return (
    <label className="block">
      <span className="label">{label}</span>
      <input
        className="field"
        inputMode="decimal"
        value={value}
        placeholder={placeholder}
        onChange={(event) => onChange(event.target.value)}
        onBlur={onBlur}
      />
    </label>
  );
}

function usePlatesEditor(
  plates: PlatesConfig,
  unit: WeightUnit,
  onSave: (plates: PlatesConfig) => void,
) {
  const show = (value: number) => String(displayWeight(value, unit));
  const [bar, setBar] = useState(show(plates.bar));
  const [dumbbell, setDumbbell] = useState(show(plates.dumbbell));
  const [otherBar, setOtherBar] = useState(show(plates.otherBar));
  const [list, setList] = useState(plates.plates.map(show).join(', '));
  useEffect(() => {
    setBar(show(plates.bar));
    setDumbbell(show(plates.dumbbell));
    setOtherBar(show(plates.otherBar));
    setList(plates.plates.map(show).join(', '));
  }, [plates, unit]);
  const number = (text: string, fallback: number) => {
    const value = Number(text.replace(',', '.'));
    return Number.isFinite(value) && value >= 0 ? toKg(value, unit) : fallback;
  };
  const save = (next: Partial<PlatesConfig>) => onSave({ ...plates, ...next });
  const saveList = () => {
    const values = list
      .split(/[,\s]+/)
      .map((item) => Number(item.replace(',', '.')))
      .filter((value) => Number.isFinite(value) && value > 0)
      .map((value) => toKg(value, unit));
    const tidy = [...new Set(values)].sort((a, b) => b - a);
    if (tidy.length > 0) save({ plates: tidy });
    else setList(plates.plates.map(show).join(', '));
  };
  return {
    bar,
    setBar,
    dumbbell,
    setDumbbell,
    otherBar,
    setOtherBar,
    list,
    setList,
    saveBar: () => save({ bar: number(bar, plates.bar) }),
    saveDumbbell: () => save({ dumbbell: number(dumbbell, plates.dumbbell) }),
    saveOtherBar: () => save({ otherBar: number(otherBar, plates.otherBar) }),
    saveList,
  };
}

const isDefaultPlates = ({ plates, ...bars }: PlatesConfig): boolean => {
  const { plates: usual, ...usualBars } = DEFAULT_PLATES;
  return (
    plates.join() === usual.join() &&
    bars.bar === usualBars.bar &&
    bars.dumbbell === usualBars.dumbbell &&
    bars.otherBar === usualBars.otherBar
  );
};

function PlatesEditor({
  plates,
  unit,
  onSave,
}: {
  plates: PlatesConfig;
  unit: WeightUnit;
  onSave: (plates: PlatesConfig) => void;
}) {
  const editor = usePlatesEditor(plates, unit, onSave);
  return (
    <div className="grid gap-3 px-4 py-3 sm:grid-cols-2 lg:px-0">
      <PlateField
        label={t('Bar ({unit})', { unit })}
        value={editor.bar}
        onChange={editor.setBar}
        onBlur={editor.saveBar}
      />
      <PlateField
        label={t('Dumbbell handle ({unit})', { unit })}
        value={editor.dumbbell}
        onChange={editor.setDumbbell}
        onBlur={editor.saveDumbbell}
      />
      <PlateField
        label={t('Other bar, e.g. EZ ({unit})', { unit })}
        value={editor.otherBar}
        onChange={editor.setOtherBar}
        onBlur={editor.saveOtherBar}
      />
      <PlateField
        label={t('Plates you own ({unit})', { unit })}
        value={editor.list}
        onChange={editor.setList}
        onBlur={editor.saveList}
        placeholder="25, 20, 15, 10, 5, 2.5, 1.25"
      />
      {!isDefaultPlates(plates) && (
        <button
          type="button"
          className="link justify-self-start text-sm sm:col-span-2"
          onClick={() => onSave(DEFAULT_PLATES)}
        >
          {t('Restore defaults')}
        </button>
      )}
    </div>
  );
}

export function PlatesSection() {
  const { prefs, update } = usePreferences();
  const plates = prefs.plates ?? DEFAULT_PLATES;
  return (
    <SettingsGroup label={t('Plates')}>
      <SwitchRow
        icon={Calculator}
        tone="bl"
        title={t('Plates calculator')}
        subtitle={t('Shows what to load on the bar for a weight')}
        checked={prefs.showPlatesCalculator}
        onChange={(value) => void update({ [KEY.showPlatesCalculator]: value })}
      />
      <Dimmed rows when={!prefs.showPlatesCalculator}>
        <SettingsRow
          icon={Dumbbell}
          tone="bl"
          title={t('Bars and plates')}
          subtitle={t(
            '{weight} bar · {sizes, plural, one{{sizes} plate sizes} other{{sizes} plate sizes}}',
            {
              weight: formatWeightOf(plates.bar, prefs.weightUnit),
              sizes: plates.plates.length,
            },
          )}
        />
        <PlatesEditor
          plates={plates}
          unit={prefs.weightUnit}
          onSave={(next) => void update({ [KEY.plates]: next as unknown as JsonValue })}
        />
      </Dimmed>
    </SettingsGroup>
  );
}

export function WeekPlannerSection() {
  const { prefs, raw, update } = usePreferences();
  const current = raw[KEY.weekPlanner];
  const base = current && typeof current === 'object' && !Array.isArray(current) ? current : {};
  return (
    <SettingsGroup label={t('Week planner')}>
      <ChoiceRow
        icon={CalendarRange}
        tone="pu"
        title={t('Minimum rest days')}
        hint={t('Days with nothing planned the weekly planner keeps free.')}
        options={[
          { value: '0', label: '0' },
          { value: '1', label: '1' },
          { value: '2', label: '2' },
          { value: '3', label: '3' },
        ]}
        value={String(prefs.weekPlanner.minRestDays)}
        onChange={(value) =>
          void update({
            [KEY.weekPlanner]: {
              ...base,
              minRestDays: Number(value),
            } as unknown as JsonValue,
          })
        }
      />
    </SettingsGroup>
  );
}
