import { useMemo } from 'react';
import type { MuscleRow } from '../api/types';
import { muscleName } from '../stats/words';
import type { Opens, TipText } from '../ui/charts/ChartParts';
import { cn } from '../ui/cn';
import { BodyFigure } from './BodyFigure';
import type { FigureView } from './viewParts';
import { legendOf, viewTip } from './views';
import { t } from '../text/text';

interface MuscleFigureProps {
  muscles: readonly MuscleRow[];
  view: FigureView;
  opensOf: (muscle: string) => Opens | undefined;
  marked?: string | null | undefined;
  onRead?: ((muscle: string | null) => void) | undefined;
  /** Muscles outside it are left bare, like those of another part of the body. */
  isShown?: ((entry: MuscleRow) => boolean) | undefined;
  className?: string | undefined;
}

/** The body coloured by one view of the statistics, with what each muscle stands at in the box. */
export function MuscleFigure(props: MuscleFigureProps) {
  const { muscles, view, opensOf, isShown = () => true, ...figure } = props;
  const byName = useMemo(() => new Map(muscles.map((entry) => [entry.muscle, entry])), [muscles]);
  const colorOf = (muscle: string) => {
    const entry = byName.get(muscle);
    return entry && isShown(entry) ? view.stateOf(entry).color : 'var(--figure-body)';
  };
  const tipOf = (muscle: string): TipText => {
    const entry = byName.get(muscle);
    const opens = opensOf(muscle);
    return entry ? viewTip(view, entry, opens) : { title: muscleName(muscle), rows: [], opens };
  };
  return (
    <BodyFigure
      {...figure}
      label={t('Muscles, {view}', { view: view.label })}
      colorOf={colorOf}
      tipOf={tipOf}
    />
  );
}

/** What the colours mean, in words, with how many muscles are in each state. */
export function FigureLegend({
  view,
  muscles,
  className,
}: {
  view: FigureView;
  muscles: readonly MuscleRow[];
  className?: string;
}) {
  if (view.scale) {
    const { from, to, colors } = view.scale;
    return (
      <p className={cn('flex items-center gap-2.5 text-xs text-mu', className)}>
        {from}
        <span
          className="h-1.5 flex-1 rounded-full"
          style={{ background: `linear-gradient(to right, ${colors.join(', ')})` }}
        />
        {to}
      </p>
    );
  }
  return (
    <ul className={cn('flex flex-wrap gap-x-4 gap-y-1 text-xs text-mu', className)}>
      {legendOf(view, muscles).map(({ key, label, color, count }) => (
        <li key={key} className="flex items-center gap-1.5">
          <span className="h-2.5 w-2.5 rounded-[3px]" style={{ background: color }} />
          {label}
          <span className="tabular-nums text-tx">{count}</span>
        </li>
      ))}
    </ul>
  );
}

/** The state of a muscle in words, its dot in the colour the figure gives it. */
export function StateWord({ color, children }: { color: string; children: string }) {
  return (
    <span className="inline-flex gap-1.5 text-[13px] leading-5 text-mu">
      <span className="mt-1.5 h-2 w-2 shrink-0 rounded-full" style={{ background: color }} />
      {children}
    </span>
  );
}
