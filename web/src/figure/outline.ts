import {
  FIGURE_WIDTH,
  MUSCLES,
  OUTLINE,
  type BodySide,
  type Corner,
  type MuscleShape,
} from './bodyShapes';

/** The app's `roundedOutline` (`body_figure.dart`): a closed curve that bends at each corner. */

const TENSION = 0.5;
const text = (value: number) => String(Math.round(value * 1000) / 1000);
const point = (x: number, y: number) => `${text(x)} ${text(y)}`;

export function roundedOutline(corners: readonly Corner[]): string {
  const at = (index: number): Corner => corners[index % corners.length] ?? [0, 0];
  const count = corners.length;
  const curves = corners.map((from, index) => {
    const before = at(index + count - 1);
    const to = at(index + 1);
    const after = at(index + 2);
    const pull = TENSION / 3;
    return `C${[
      point(from[0] + (to[0] - before[0]) * pull, from[1] + (to[1] - before[1]) * pull),
      point(to[0] - (after[0] - from[0]) * pull, to[1] - (after[1] - from[1]) * pull),
      point(to[0], to[1]),
    ].join(' ')}`;
  });
  const [x, y] = at(0);
  return `M${point(x, y)}${curves.join('')}Z`;
}

const mirrored = (corners: readonly Corner[]): Corner[] =>
  corners.map(([x, y]) => [FIGURE_WIDTH - x, y]);

/** A shape and, for a paired one, its mirror image. */
const paths = ({ corners, isPaired }: Pick<MuscleShape, 'corners' | 'isPaired'>): string[] => [
  roundedOutline(corners),
  ...(isPaired ? [roundedOutline(mirrored(corners))] : []),
];

export const BODY_PATH = OUTLINE.flatMap((corners) => paths({ corners, isPaired: true })).join('');

const drawn = (side: BodySide) =>
  MUSCLES[side].map((shape) => ({ muscle: shape.muscle, path: paths(shape).join('') }));

export const MUSCLE_PATHS = { front: drawn('front'), back: drawn('back') };

/** Every muscle of the figure once: the front from head to toe, then what only the back shows. */
export const FIGURE_MUSCLES: readonly string[] = [
  ...new Set([...MUSCLES.front, ...MUSCLES.back].map(({ muscle }) => muscle)),
];
