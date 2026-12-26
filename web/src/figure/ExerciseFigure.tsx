import { useMemo } from 'react';
import { muscleName } from '../stats/words';
import type { Opens, TipText } from '../ui/charts/ChartParts';
import { RowMark } from '../ui/charts/RowMark';
import { BodyFigure, BodyPicture } from './BodyFigure';
import { exerciseShares } from './muscleShares';
import { t } from '../text/text';

/** Which muscles an exercise works: the main ones in full colour, the helpers lighter. */

export interface Worked {
  primary: readonly string[];
  secondary: readonly string[];
}

const HELPER = 'color-mix(in srgb, var(--ac) 42%, var(--figure-body))';

/** The muscles that take all of a set, and those that take a part of it, the larger part first. */
export function workedMuscles({ primary, secondary }: Worked) {
  const shares = [...exerciseShares(primary, secondary)].sort(([, a], [, b]) => b - a);
  const named = (isMain: boolean) =>
    shares.filter(([, share]) => share >= 1 === isMain).map(([muscle]) => muscle);
  return { main: named(true), helpers: named(false) };
}

function useColors(worked: Worked) {
  return useMemo(() => {
    const { main, helpers } = workedMuscles(worked);
    return {
      main,
      helpers,
      colorOf: (muscle: string) =>
        main.includes(muscle)
          ? 'var(--ac)'
          : helpers.includes(muscle)
            ? HELPER
            : 'var(--figure-body)',
    };
  }, [worked]);
}

const KEYS = [
  { name: t('Main'), color: 'var(--ac)' },
  { name: t('Helper'), color: HELPER },
];

export function ExerciseFigure({
  worked,
  opensOf,
  className,
}: {
  worked: Worked;
  opensOf: (muscle: string) => Opens | undefined;
  className?: string;
}) {
  const { main, helpers, colorOf } = useColors(worked);
  const tipOf = (muscle: string): TipText => {
    const isMain = main.includes(muscle);
    const isWorked = isMain || helpers.includes(muscle);
    return {
      title: muscleName(muscle),
      rows: isWorked
        ? [
            {
              name: isMain ? t('Main muscle') : t('Helper'),
              color: colorOf(muscle),
              value: isMain ? t('a whole set') : t('a part of a set'),
            },
          ]
        : [],
      note: isWorked ? undefined : t('Not worked by this exercise'),
      opens: opensOf(muscle),
    };
  };
  return (
    <div className={className}>
      <BodyFigure label={t('Muscles it works')} colorOf={colorOf} tipOf={tipOf} />
      <ul className="mt-2 flex gap-x-4 text-xs text-mu">
        {KEYS.map(({ name, color }) => (
          <li key={name} className="flex items-center gap-1.5">
            <span className="h-2.5 w-2.5 rounded-[3px]" style={{ background: color }} />
            {name}
          </li>
        ))}
      </ul>
    </div>
  );
}

/** The names of the muscles in a list; under the pointer they show on the body. */
export function MusclesWord({
  worked,
  name,
  opens,
  children,
}: {
  worked: Worked;
  /** The exercise. */
  name: string;
  opens?: Opens | undefined;
  children: string;
}) {
  return (
    <RowMark
      opens={opens}
      at={0}
      className="max-w-full truncate"
      tip={<WorkedTip worked={worked} name={name} opens={opens?.text} />}
    >
      {() => children}
    </RowMark>
  );
}

function WorkedTip({
  worked,
  name,
  opens,
}: {
  worked: Worked;
  name: string;
  opens: string | undefined;
}) {
  const { main, helpers, colorOf } = useColors(worked);
  const lines = [
    { label: t('Main'), muscles: main },
    { label: t('Helpers'), muscles: helpers },
  ].filter(({ muscles }) => muscles.length > 0);
  return (
    <div className="w-44 whitespace-normal">
      <p className="text-mu">{name}</p>
      <BodyPicture colorOf={colorOf} marked={null} className="my-1.5" />
      {lines.map(({ label, muscles }) => (
        <p key={label}>
          <span className="text-mu">{label}: </span>
          {muscles.map(muscleName).join(', ')}
        </p>
      ))}
      {opens && <p className="chart-tip-opens">{opens}</p>}
    </div>
  );
}
