import { platesAt } from '../../../live/plates/plateLoading';
import {
  changedStack,
  hasPlate,
  plateChoices,
  toggledPlate,
  withPlates,
  type Stack,
} from '../../../gyms/weights/loadedWeights';
import { shownWeight, withPart } from '../../../gyms/weights/weightLists';
import type { PlatesConfig } from '../../../prefs/appPrefs';
import { CheckLabel } from '../../../ui/CheckLabel';
import { WeightField } from './WeightField';
import type { WeightsProps } from './WeightListEditor';
import { t, tc } from '../../../text/text';

/** The bars and plates: those of the settings, or the gym's own. */
export function PlatesEditor({
  weights,
  unit,
  settings,
  onChange,
}: WeightsProps & { settings: PlatesConfig }) {
  const own = weights?.plates ? platesAt({ weights }, settings) : null;
  const set = (plates: PlatesConfig | null) => onChange(withPlates(weights, plates));
  const bar = (part: 'bar' | 'dumbbell' | 'otherBar', label: string) =>
    own && (
      <WeightField
        label={label}
        kilograms={own[part]}
        unit={unit}
        onCommit={(kilograms) => {
          set({ ...own, [part]: kilograms });
          return true;
        }}
      />
    );
  return (
    <>
      <CheckLabel checked={own !== null} onChange={(on) => set(on ? settings : null)}>
        {t('This gym has its own bar and plates')}
      </CheckLabel>
      {own ? (
        <>
          <div className="mt-2 grid grid-cols-[repeat(auto-fit,minmax(120px,1fr))] gap-2">
            {bar('bar', tc('equipment', 'Bar'))}
            {bar('dumbbell', t('Dumbbell handle'))}
            {bar('otherBar', t('Other bar'))}
          </div>
          <p className="label mt-3">{t('Plates')}</p>
          <div className="grid grid-cols-[repeat(auto-fill,minmax(84px,1fr))] gap-x-3">
            {plateChoices(unit, own.plates).map((kg) => (
              <CheckLabel
                key={kg}
                checked={hasPlate(own, kg)}
                onChange={() => set(toggledPlate(own, kg))}
              >
                <span className="whitespace-nowrap tabular-nums">{shownWeight(kg, unit)}</span>
              </CheckLabel>
            ))}
          </div>
        </>
      ) : (
        <p className="text-[13px] text-mu">
          {t('Otherwise the bars and plates from Settings are used.')}
        </p>
      )}
    </>
  );
}

/** The machines' stack: from the lightest to the heaviest in even steps. */
export function StackEditor({ weights, unit, usual, onChange }: WeightsProps & { usual: Stack }) {
  const stack = weights?.stack ?? usual;
  const field = (part: keyof Pick<Stack, 'min' | 'max' | 'step'>, label: string) => (
    <WeightField
      label={label}
      kilograms={stack[part]}
      unit={unit}
      onCommit={(kilograms) => {
        const next = changedStack(stack, { [part]: kilograms });
        if (next) onChange(withPart(weights, 'stack', next));
        return next !== null;
      }}
    />
  );
  return (
    <div className="grid grid-cols-3 gap-2">
      {field('min', t('Lightest'))}
      {field('max', t('Heaviest'))}
      {field('step', tc('weight', 'Step'))}
    </div>
  );
}
