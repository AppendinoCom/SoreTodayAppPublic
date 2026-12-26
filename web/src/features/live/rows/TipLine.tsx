import { Target, TrendingDown, TrendingUp, type LucideIcon } from 'lucide-react';
import type { LiveExercise, LiveSet } from '../../../api/types';
import { tipReason, tipTarget, type SetTip } from '../../../live/sets/tipText';
import { maxOfOther } from '../../../live/sets/setPercent';
import { cn } from '../../../ui/cn';
import { useLivePage } from '../livePageContext';

const TREND: Record<SetTip['trend'], { icon: LucideIcon; tone: string }> = {
  up: { icon: TrendingUp, tone: 'text-gr' },
  down: { icon: TrendingDown, tone: 'text-am' },
  steady: { icon: Target, tone: 'text-mu' },
};

/**
 * Where the numbers in the fields of a set come from: what to load, how many reps to aim for and
 * why. Under the set to do next, as in the app; the next value of a list under every set it is for.
 */
export function TipLine({
  exercise,
  line,
  current,
}: {
  exercise: LiveExercise;
  line: LiveSet;
  current: boolean;
}) {
  const { units } = useLivePage();
  const { tip } = line;
  if (!tip || line.logged !== null) return null;
  if (!current && tip.reason !== 'harderChoice') return null;
  const { icon: Icon, tone } = TREND[tip.trend];
  const target = tipTarget(tip, units, exercise.easy_week !== null);
  return (
    <span className="set-tip" data-testid="set-tip">
      <Icon size={14} className={cn('mt-px shrink-0', tone)} aria-hidden />
      <span className="min-w-0">
        {target && <span className="mr-1 font-medium tabular-nums text-tx">{target}</span>}{' '}
        {tipReason(tip, exercise.progression, units.weight, maxOfOther(exercise))}
      </span>
    </span>
  );
}
