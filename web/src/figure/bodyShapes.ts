/**
 * The body the app draws (`app/lib/features/common/recovery/body_shapes.dart`), corner for corner:
 * `bodyShapes.test.ts` fails when the two part. All of it lies in a box of 100 by 220.
 */

export type BodySide = 'front' | 'back';
export type Corner = readonly [x: number, y: number];

export const FIGURE_WIDTH = 100;
export const FIGURE_HEIGHT = 220;

/** The head: its left, top, right and bottom. */
export const HEAD = [41.6, 2, 58.4, 23] as const;

/** A muscle on the right half; a paired one is drawn again mirrored. */
export interface MuscleShape {
  muscle: string;
  isPaired: boolean;
  corners: readonly Corner[];
}

/** What lies under the muscles, as one half: the trunk, an arm, a leg. */
export const OUTLINE: readonly (readonly Corner[])[] = [
  [
    [50, 25],
    [55.5, 26],
    [57, 30],
    [67, 33.5],
    [77, 36],
    [80.5, 43],
    [79, 53],
    [68.5, 58],
    [67.5, 72],
    [65.5, 86],
    [67, 98],
    [70, 110],
    [60, 114],
    [50, 114],
  ],
  [
    [72, 40],
    [80, 41.5],
    [82, 60],
    [81.5, 78],
    [85.5, 95],
    [87, 110],
    [87, 120],
    [84, 126],
    [80.5, 124],
    [79, 112],
    [74.5, 96],
    [71.5, 78],
    [70.5, 60],
  ],
  [
    [50.6, 106],
    [70, 105],
    [70.5, 126],
    [68, 150],
    [68, 166],
    [67, 186],
    [63.5, 203],
    [67, 211],
    [63, 215],
    [55.5, 214.5],
    [54.5, 204],
    [55.5, 186],
    [54, 166],
    [54, 150],
    [51.2, 128],
  ],
];

/** In the order they are drawn: a later one lies over the ones before. */
export const MUSCLES: Readonly<Record<BodySide, readonly MuscleShape[]>> = {
  front: [
    {
      muscle: 'Neck',
      isPaired: false,
      corners: [
        [46.4, 24],
        [53.6, 24],
        [53.2, 31],
        [46.8, 31],
      ],
    },
    {
      muscle: 'Traps',
      isPaired: true,
      corners: [
        [54.6, 27],
        [57.2, 28.4],
        [65.5, 33.4],
        [58, 34.6],
        [54.4, 32.4],
      ],
    },
    {
      muscle: 'Front Delts',
      isPaired: true,
      corners: [
        [65.4, 35.4],
        [72.6, 36.4],
        [74.8, 44],
        [75.2, 51.6],
        [69.4, 50],
        [66, 43.4],
      ],
    },
    {
      muscle: 'Side Delts',
      isPaired: true,
      corners: [
        [74.2, 37],
        [79, 40.5],
        [80, 49],
        [76.6, 52.5],
        [76.2, 44],
      ],
    },
    {
      muscle: 'Chest',
      isPaired: true,
      corners: [
        [51, 37],
        [63.6, 36.2],
        [65.4, 45],
        [67.4, 52.4],
        [59, 56.6],
        [51, 54.6],
      ],
    },
    {
      muscle: 'Biceps',
      isPaired: true,
      corners: [
        [72.4, 53.4],
        [79, 54.4],
        [80.6, 66],
        [79, 77],
        [73.6, 76.6],
        [71.8, 64],
      ],
    },
    {
      muscle: 'Forearms',
      isPaired: true,
      corners: [
        [73.5, 80],
        [80.5, 80],
        [84, 94],
        [85.5, 108],
        [81, 110.5],
        [76.5, 96],
      ],
    },
    {
      muscle: 'Serratus',
      isPaired: true,
      corners: [
        [60.6, 58.6],
        [66.6, 56],
        [66.8, 65],
        [63, 68.6],
      ],
    },
    {
      muscle: 'Abs',
      isPaired: false,
      corners: [
        [44, 58],
        [56, 58],
        [57.4, 76],
        [55.6, 94],
        [50, 101],
        [44.4, 94],
        [42.6, 76],
      ],
    },
    {
      muscle: 'Obliques',
      isPaired: true,
      corners: [
        [59, 61],
        [62.4, 70.6],
        [65, 80],
        [64.6, 92],
        [58.4, 97],
        [59.2, 78],
      ],
    },
    {
      muscle: 'Hip Flexors',
      isPaired: true,
      corners: [
        [52, 102.4],
        [57.4, 99.6],
        [62.6, 96.6],
        [60.4, 104.6],
        [54, 108.6],
      ],
    },
    {
      muscle: 'Abductors',
      isPaired: true,
      corners: [
        [64.6, 97],
        [68.6, 101],
        [69.6, 113],
        [65.8, 112.4],
        [63.4, 104],
      ],
    },
    {
      muscle: 'Adductors',
      isPaired: true,
      corners: [
        [51.4, 110],
        [55.4, 110.6],
        [54.4, 128],
        [52.6, 140],
        [51.4, 126],
      ],
    },
    {
      muscle: 'Quads',
      isPaired: true,
      corners: [
        [57.4, 108.4],
        [64, 115],
        [69, 117],
        [69.6, 133],
        [66.6, 150],
        [58.4, 153],
        [55, 142],
        [55.8, 124],
      ],
    },
    {
      muscle: 'Calves',
      isPaired: true,
      corners: [
        [56.4, 162],
        [63.4, 160.4],
        [66.6, 172],
        [64.6, 192],
        [59.6, 198],
        [56.2, 180],
      ],
    },
  ],
  back: [
    {
      muscle: 'Neck',
      isPaired: false,
      corners: [
        [46.4, 23],
        [53.6, 23],
        [53.4, 28.4],
        [46.6, 28.4],
      ],
    },
    {
      muscle: 'Traps',
      isPaired: false,
      corners: [
        [50, 28.6],
        [56.6, 30.6],
        [66.4, 35],
        [57.6, 42],
        [54, 56],
        [50, 65],
        [46, 56],
        [42.4, 42],
        [33.6, 35],
        [43.4, 30.6],
      ],
    },
    {
      muscle: 'Rear Delts',
      isPaired: true,
      corners: [
        [66.4, 36.8],
        [73.4, 36.6],
        [75.4, 43.6],
        [72.4, 51],
        [66.6, 46.6],
      ],
    },
    {
      muscle: 'Side Delts',
      isPaired: true,
      corners: [
        [74.2, 37],
        [79, 40.5],
        [80, 49],
        [76.6, 52.5],
        [76.2, 44],
      ],
    },
    {
      muscle: 'Mid Back',
      isPaired: true,
      corners: [
        [58.6, 44.6],
        [65.4, 48.4],
        [66.6, 56],
        [58.6, 62.4],
        [55.6, 57],
      ],
    },
    {
      muscle: 'Lats',
      isPaired: true,
      corners: [
        [59, 64.4],
        [67, 58.4],
        [67.4, 71],
        [64.6, 84],
        [57.6, 89.6],
        [53.6, 80],
        [54.6, 66.6],
      ],
    },
    {
      muscle: 'Lower Back',
      isPaired: false,
      corners: [
        [50, 68.6],
        [52.6, 72],
        [55.6, 91],
        [54, 98],
        [50, 100],
        [46, 98],
        [44.4, 91],
        [47.4, 72],
      ],
    },
    {
      muscle: 'Obliques',
      isPaired: true,
      corners: [
        [58.6, 92],
        [64.8, 86.6],
        [65.2, 95.4],
        [58.4, 98],
      ],
    },
    {
      muscle: 'Triceps',
      isPaired: true,
      corners: [
        [72.4, 53.4],
        [79, 54.4],
        [80.6, 66],
        [79, 77],
        [73.6, 76.6],
        [71.8, 64],
      ],
    },
    {
      muscle: 'Forearms',
      isPaired: true,
      corners: [
        [73.5, 80],
        [80.5, 80],
        [84, 94],
        [85.5, 108],
        [81, 110.5],
        [76.5, 96],
      ],
    },
    {
      muscle: 'Glutes',
      isPaired: true,
      corners: [
        [51, 101.4],
        [60, 99.4],
        [67.6, 104],
        [69.2, 116],
        [60, 122],
        [51, 119.6],
      ],
    },
    {
      muscle: 'Hamstrings',
      isPaired: true,
      corners: [
        [52.4, 124],
        [60, 125.4],
        [69.2, 120],
        [69.6, 134],
        [66.6, 152],
        [58.4, 154],
        [54, 142],
      ],
    },
    {
      muscle: 'Calves',
      isPaired: true,
      corners: [
        [55.6, 158.4],
        [62, 156.4],
        [67.4, 166],
        [66.4, 180],
        [62.4, 194],
        [58.2, 198],
        [55.4, 178],
      ],
    },
  ],
};
