import { CABLE_COLUMNS, COARSE_ITEMS } from './gym-items.js';

/**
 * Which items an exercise that only says "machine" or "cable" is done on, by the words of its name
 * (the app's `coarse_rules.dart`). The first rule that fits decides.
 */

type Rule = readonly [words: RegExp, items: readonly string[]];

const MACHINE: readonly Rule[] = [
  [/assisted/, ['assisted-pull-up']],
  [/lying.*leg curl/, ['lying-leg-curl']],
  [/seated.*leg curl/, ['seated-leg-curl']],
  [/(kneeling|standing).*leg curl/, ['standing-leg-curl']],
  [/leg curl/, ['lying-leg-curl', 'seated-leg-curl', 'standing-leg-curl']],
  [/leg extension/, ['leg-extension']],
  [/seated .*calf|calf .*seated|seated calf/, ['seated-calf-raise']],
  [/calf/, ['standing-calf-raise', 'leg-press']],
  [/leg press/, ['leg-press']],
  [/hip abduction/, ['hip-abductor']],
  [/hip adduction/, ['hip-adductor']],
  [/hip extension|kickback/, ['glute-kickback-machine']],
  [/hip thrust|glute bridge/, ['hip-thrust-machine']],
  [/reverse hyper/, ['reverse-hyper']],
  [/back extension|good morning/, ['back-extension-machine']],
  [/crunch|leg raise/, ['ab-crunch-machine']],
  [/twist/, ['rotary-torso']],
  [/pullover/, ['pullover-machine']],
  [/incline .*press/, ['incline-chest-press']],
  [/chest press|inner chest|decline .*press/, ['chest-press']],
  [/fly|pec deck/, ['pec-deck']],
  [/shoulder press|military press/, ['shoulder-press']],
  [/lateral raise/, ['lateral-raise-machine']],
  [/t bar/, ['t-bar-row']],
  [/pulldown|vertical row/, ['lat-pulldown', 'pulldown-machine']],
  [/row/, ['row-machine']],
  [/curl/, ['bicep-curl-machine']],
  [/tricep|dip/, ['triceps-machine']],
  [/squat/, ['hack-squat', 'pendulum-squat', 'belt-squat']],
  [/gripper/, ['hand-gripper']],
];

const CARDIO: readonly Rule[] = [
  [/cross trainer|elliptical/, ['elliptical']],
  [/hands? bike|arm (bike|ergometer)/, ['arm-ergometer']],
  [/bike|cycl/, ['stationary-bike', 'spin-bike', 'recumbent-bike', 'air-bike']],
  [/ski/, ['ski-erg']],
  [/step ?mill|stair/, ['stair-climber']],
  [/treadmill/, ['treadmill']],
  [/row/, ['rowing-machine']],
];

const CABLE: readonly Rule[] = [
  [/straight arm|one arm .*pulldown|kneeling .*pulldown/, CABLE_COLUMNS],
  [/pulldown/, ['lat-pulldown']],
  [/one arm|single arm/, CABLE_COLUMNS],
  [/fly|cross ?over|crossovers/, ['cable-crossover', 'dual-cable']],
  [/seated .*row|row .*seated/, [...CABLE_COLUMNS, 'seated-cable-row']],
  [/./, CABLE_COLUMNS],
];

const RULES: Readonly<Record<string, readonly Rule[]>> = {
  machine: MACHINE,
  'sled-machine': [
    [/hack|lying squat/, ['hack-squat', 'pendulum-squat']],
    [/press|calf|45/, ['leg-press']],
  ],
  'cardio-machine': CARDIO,
  cable: CABLE,
  band: [
    [/assisted/, ['pull-up-bands']],
    [/abduction|monster|lateral walk|hip lift|glute|clam/, ['loop-bands', 'resistance-bands']],
    [/./, ['resistance-bands', 'pull-up-bands']],
  ],
  rope: [
    [/battl/, ['battle-ropes']],
    [/climb|london bridge/, ['climbing-rope']],
    [/jump|skip/, ['jump-rope']],
    [/stretch|pose|peroneal|tibialis/, ['stretching-strap', 'resistance-bands']],
  ],
  'added-weight': [
    [/pull up|chin|dip|muscle up/, ['dip-belt', 'weight-vest', 'dumbbell', 'kettlebell']],
    [/./, [...COARSE_ITEMS['added-weight']!, 'medicine-ball']],
  ],
};

/** The items of the coarse word `id` for an exercise of this name; undefined when no rule knows it. */
export const ruledItems = (id: string, name: string): readonly string[] | undefined =>
  RULES[id]?.find(([words]) => words.test(name))?.[1];
