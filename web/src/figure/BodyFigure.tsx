import { useEffect, useId, useRef } from 'react';
import { TipRows, tipSentence, type TipText } from '../ui/charts/ChartParts';
import { ReadingTip } from '../ui/charts/ReadingTip';
import { canOpen, useOpen } from '../ui/charts/useOpen';
import { markUnder, useReading, type Spot } from '../ui/charts/useReading';
import { cn } from '../ui/cn';
import { FIGURE_HEIGHT, FIGURE_WIDTH, HEAD, type BodySide } from './bodyShapes';
import { BODY_PATH, FIGURE_MUSCLES, MUSCLE_PATHS } from './outline';
import { t, tc } from '../text/text';

const SIDES: readonly BodySide[] = ['front', 'back'];
const SIDE_NAMES: Record<BodySide, string> = {
  front: tc('side', 'Front'),
  back: tc('side', 'Back'),
};

const GRID = 'grid grid-cols-2 gap-x-[6%]';

const NEXT: Record<string, number> = { ArrowRight: 1, ArrowDown: 1, ArrowLeft: -1, ArrowUp: -1 };

/** The arrows go through the muscles from head to toe and round again. */
export function stepMuscle(key: string, now: number | null, count: number): number | undefined {
  const move = NEXT[key];
  if (key === 'Home') return 0;
  if (key === 'End') return count - 1;
  if (move === undefined) return undefined;
  return now === null ? 0 : (now + move + count) % count;
}

interface BodyFigureProps {
  /** What the colours say, for a screen reader. */
  label: string;
  /** The fill of a muscle, any CSS colour. */
  colorOf: (muscle: string) => string;
  /** What the box says of a muscle, and what a click on it opens. */
  tipOf: (muscle: string) => TipText;
  /** A muscle marked from outside, like that of the row the pointer is on. */
  marked?: string | null | undefined;
  /** The muscle the pointer or the arrows are on. */
  onRead?: ((muscle: string | null) => void) | undefined;
  className?: string | undefined;
}

/**
 * The body from the front and from the back, each muscle in a colour of the caller's. It reads
 * like a chart: the box beside the pointer, the arrows from muscle to muscle, a click or Enter to
 * what is behind it.
 */
export function BodyFigure(props: BodyFigureProps) {
  const { label, colorOf, tipOf, marked, onRead, className } = props;
  const box = useRef<HTMLDivElement>(null);
  const hint = useId();
  const open = useOpen();
  const opensOf = (index: number) => tipOf(FIGURE_MUSCLES[index] ?? '').opens;
  const reading = useReading({
    box,
    count: FIGURE_MUSCLES.length,
    markAt: (spot) => markUnder(box.current, spot),
    spotOf: (index) => outerEdge(box.current, index),
    canPick: (index) => canOpen(opensOf(index)),
    onPick: (index) => open(opensOf(index)),
    step: stepMuscle,
    start: 0,
  });
  const read = reading.active === null ? null : (FIGURE_MUSCLES[reading.active] ?? null);
  useEffect(() => onRead?.(read), [onRead, read]);
  return (
    <div
      ref={box}
      role="group"
      tabIndex={0}
      aria-label={label}
      aria-describedby={hint}
      className={cn(GRID, 'rounded-control', className)}
      {...reading.handlers}
      style={reading.isOpening ? { cursor: 'pointer' } : undefined}
    >
      <Sides colorOf={colorOf} marked={read ?? marked ?? null} />
      <span id={hint} className="sr-only" aria-live="polite">
        {read === null
          ? t('Use the arrow keys to go through the muscles.')
          : tipSentence(tipOf(read))}
      </span>
      <ReadingTip reading={reading}>{read !== null && <TipRows {...tipOf(read)} />}</ReadingTip>
    </div>
  );
}

/** Where the box goes for the keyboard: beside the muscle, not over it. */
function outerEdge(box: HTMLElement | null, index: number): Spot {
  const rect = (box?.querySelector(`[data-mark="${index}"]`) ?? box)?.getBoundingClientRect();
  return rect ? { x: rect.right, y: rect.top + rect.height / 2 } : { x: 0, y: 0 };
}

const [left, top, right, bottom] = HEAD;

interface SidesProps extends Pick<BodyFigureProps, 'colorOf'> {
  marked: string | null;
}

const Sides = (props: SidesProps) =>
  SIDES.map((side) => <Side key={side} side={side} {...props} />);

/** The same picture without anything to read, for where it only illustrates. */
export function BodyPicture({ className, ...props }: SidesProps & { className?: string }) {
  return (
    <div className={cn(GRID, className)} aria-hidden>
      <Sides {...props} />
    </div>
  );
}

function Side({ side, colorOf, marked }: SidesProps & { side: BodySide }) {
  const muscles = MUSCLE_PATHS[side];
  return (
    <figure className="min-w-0">
      <svg viewBox={`0 0 ${FIGURE_WIDTH} ${FIGURE_HEIGHT}`} aria-hidden className="block w-full">
        <ellipse
          className="figure-body"
          cx={(left + right) / 2}
          cy={(top + bottom) / 2}
          rx={(right - left) / 2}
          ry={(bottom - top) / 2}
        />
        <path className="figure-body" d={BODY_PATH} />
        {muscles.map(({ muscle, path }) => (
          <path
            key={muscle}
            className="figure-muscle"
            data-mark={FIGURE_MUSCLES.indexOf(muscle)}
            d={path}
            style={{ fill: colorOf(muscle) }}
          />
        ))}
        {muscles
          .filter(({ muscle }) => muscle === marked)
          .map(({ muscle, path }) => (
            <path key={muscle} className="figure-ring" d={path} />
          ))}
      </svg>
      <figcaption className="mt-1 text-center text-xs text-mu">{SIDE_NAMES[side]}</figcaption>
    </figure>
  );
}
