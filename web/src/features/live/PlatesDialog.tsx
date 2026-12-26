import { useState } from 'react';
import { Link } from 'react-router-dom';
import type { LiveExercise } from '../../api/types';
import { useGymNow } from '../../gyms/useGyms';
import {
  breakDown,
  loadingOf,
  platesAt,
  type BarKind,
  type PlateBreakdown,
} from '../../live/plates/plateLoading';
import { kilograms } from '../../live/sets/setEntry';
import { plain } from '../../live/sets/setText';
import { formatNumber } from '../../lib/format';
import { displayedWeight, type WeightUnit } from '../../prefs/appPrefs';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { TextField } from '../../ui/Fields';
import { Modal } from '../../ui/Overlay';
import { t } from '../../text/text';

const BAR: Record<BarKind, string> = {
  barbell: t('Barbell'),
  dumbbell: t('Dumbbell'),
  otherBar: t('Other bar'),
  ezBar: t('EZ bar'),
  smithMachine: t('Smith machine bar'),
  trapBar: t('Trap bar'),
  none: t('No bar'),
};

/** A weight to read, in the unit of the lifter: `1.25 kg`. */
const weightText = (kilograms: number, unit: WeightUnit): string =>
  `${formatNumber(displayedWeight(kilograms, unit), 2)} ${unit}`;

/** The lifter's plates, or those of the gym they train at when it has its own. */
function usePlates() {
  const { plates } = usePreferences().prefs;
  const now = useGymNow();
  return platesAt(now.data?.gym ?? undefined, plates);
}

/** One side of the bar with its plates to scale of their weight, the heaviest inside. */
function BarSide({ perSide }: Pick<PlateBreakdown, 'perSide'>) {
  const each = perSide.flatMap(({ plate, count }) => Array.from({ length: count }, () => plate));
  const heaviest = Math.max(...each, 1);
  return (
    <div aria-hidden className="my-4 flex h-24 items-center">
      <span className="h-2 w-10 bg-bds" />
      <span className="h-5 w-1.5 bg-mu" />
      {each.map((plate, index) => (
        <span
          key={index}
          className="ml-0.5 w-2.5 rounded-[3px] bg-ac"
          style={{ height: `${30 + 66 * Math.sqrt(plate / heaviest)}%` }}
        />
      ))}
      <span className="ml-0.5 h-3 w-12 bg-bds" />
    </div>
  );
}

function PlateList({
  result,
  bar,
  unit,
}: {
  result: PlateBreakdown;
  bar: BarKind;
  unit: WeightUnit;
}) {
  if (result.perSide.length === 0)
    return <p className="text-sm text-mu">{t('No plates, just the bar.')}</p>;
  return (
    <table className="w-full text-sm tabular-nums">
      <caption className="mb-1 text-left text-[13px] text-mu">
        {bar === 'dumbbell'
          ? t('Per side of the dumbbell')
          : bar === 'none'
            ? t('Plates')
            : t('Per side')}
      </caption>
      <tbody>
        {result.perSide.map(({ plate, count }) => (
          <tr key={plate} className="border-t border-line">
            <td className="py-1.5">{weightText(plate, unit)}</td>
            <td className="py-1.5 text-right">{count} ×</td>
          </tr>
        ))}
      </tbody>
    </table>
  );
}

function NotExact({
  result,
  shown,
  onUse,
}: {
  result: PlateBreakdown;
  shown: (weight: number) => string;
  onUse: (weight: number) => void;
}) {
  const offers = [result.below, result.above].filter((weight) => weight !== null);
  return (
    <div className="mt-3 text-sm">
      <p>
        {result.target < result.bar
          ? t('{weight} is lighter than the empty bar.', { weight: shown(result.target) })
          : t("{weight} can't be loaded with your plates.", { weight: shown(result.target) })}
      </p>
      <p className="mt-1.5 flex flex-wrap gap-2">
        {offers.map((weight) => (
          <button
            key={weight}
            type="button"
            className="btn btn-secondary btn-sm"
            onClick={() => onUse(weight)}
          >
            {t('Use {weight}', { weight: shown(weight) })}
          </button>
        ))}
      </p>
    </div>
  );
}

/** What is on the bar: the weight, the sum, the picture and the plates of one side. */
function Loaded({ result, bar, unit }: { result: PlateBreakdown; bar: BarKind; unit: WeightUnit }) {
  const shown = (value: number) => weightText(value, unit);
  const side = (result.loaded - result.bar) / result.sides;
  return (
    <>
      <p className="mt-4 text-2xl font-semibold tabular-nums">{shown(result.loaded)}</p>
      <p className="text-[13px] text-mu">
        {BAR[bar]} {shown(result.bar)}
        {side > 0 &&
          ` + ${result.sides > 1 ? t('{weight} a side', { weight: shown(side) }) : shown(side)}`}
      </p>
      <BarSide perSide={result.perSide} />
      <PlateList result={result} bar={bar} unit={unit} />
    </>
  );
}

interface PlatesDialogProps {
  exercise: LiveExercise;
  bar: BarKind;
  /** Kilograms; null when the set has no weight yet. */
  weight: number | null;
  onUse: (weight: number) => void;
  onClose: () => void;
}

/** How to load a weight on the bar of the exercise with the plates the lifter has. */
export function PlatesDialog({ exercise, bar, weight, onUse, onClose }: PlatesDialogProps) {
  const { weightUnit: unit } = usePreferences().prefs;
  const loading = loadingOf(bar, usePlates());
  const [typed, setTyped] = useState(() =>
    weight === null ? '' : plain(displayedWeight(weight, unit)),
  );
  const shown = (value: number) => weightText(value, unit);
  const value = Number(typed.trim().replace(',', '.'));
  const target = typed.trim() === '' || !Number.isFinite(value) ? null : kilograms(value, unit);
  // Pounds do not land on the gram: a weight that reads the same is the same.
  const nearest = target === null ? null : loading.nearest(target);
  const isShownSame = nearest !== null && target !== null && shown(nearest) === shown(target);
  const result = target === null ? null : breakDown(isShownSame ? nearest : target, loading);
  const use = (next: number) => {
    setTyped(plain(displayedWeight(next, unit)));
    onUse(next);
  };
  return (
    <Modal open title={t('Plates')} subtitle={exercise.name ?? undefined} onClose={onClose}>
      <TextField
        label={t('Weight ({unit})', { unit })}
        inputMode="decimal"
        value={typed}
        autoFocus
        onChange={(event) => setTyped(event.target.value)}
      />
      {result && !result.exact && <NotExact result={result} shown={shown} onUse={use} />}
      {result && <Loaded result={result} bar={bar} unit={unit} />}
      <p className="mt-4 text-[13px]">
        <Link to="/profile/gym" className="link">
          {t('Change bars and plates')}
        </Link>
      </p>
    </Modal>
  );
}
