import { muscleKey, muscleRegionOf } from '../stats/muscles.js';

/** What kind of movement an exercise is and how it is loaded (the app's `movement.dart`). */

/** What the rules read of an exercise. */
export interface RankedExercise {
  id: string;
  name: string;
  primary_muscles: readonly string[];
  equipment: readonly string[];
  input_mode: string | null;
  source: string;
}

const words = (alternatives: string): RegExp => new RegExp(`\\b(${alternatives})\\b`);

/** Any of them as whole words, one or many of it. */
const names = (alternatives: string): RegExp => words(`(?:${alternatives})(?:es|s)?`);

/**
 * The first pattern found in a name decides, so the narrower one stands first. The app's table
 * (`app/lib/domain/library/movement.dart`); `fixtures/movement-families.json` holds the two together.
 */
const BY_NAME: readonly (readonly [RegExp, string])[] = [
  // A raise that is swung up is still that raise.
  [names('lateral raise swing'), 'lateralRaise'],
  [names('rear delt swing'), 'rearFly'],
  // A clean or snatch grip is a way to hold the bar, not the lift.
  [names('(clean|snatch)(?![- ]grip)|jerk|thruster|swing'), 'power'],
  [
    names('(leg|ham|hamstring) curl|(?<!reverse[- ])nordic|femoral|glute[- ]ham|inverse leg'),
    'legCurl',
  ],
  // Also done on the leg extension machine.
  [names('hip thrust'), 'bridge'],
  [names('leg extension|reverse[- ]nordic'), 'legExtension'],
  [names('calf|calves|toe (raise|press)'), 'calfRaise'],
  [names('(ad|ab)duct(ion|or)|glute kick(back|down)|donkey kick(back)?'), 'hipIsolation'],
  [names('wrist|finger|gripper|hand squeeze'), 'forearm'],
  [names('lunge|split squat|step[- ]up'), 'lunge'],
  [names('squat|leg press'), 'squat'],
  [names('(?<!(neck|london|side) )bridge|hip lift|frog pump'), 'bridge'],
  [
    names(
      'deadlift|rdl|(rack|block) pull|good morning|pull[- ]through|hyperextension|reverse hyper|back extension',
    ),
    'hinge',
  ],
  [names('upright row'), 'uprightRow'],
  [
    names(
      'revers(e)?[- ](?!grip)([^ ]+ ){0,2}(fl(ye?|ies)|cross-?over)|rear fl(ye?|ies)|rear delt(oid)?|deltoid rear|rear lateral|face pull|pull[- ]apart|reverse pec deck',
    ),
    'rearFly',
  ],
  // The cage of a dip station is no pull-up.
  [names('(pull|chin)[- ]?up(?! cage)|chin'), 'pullUp'],
  [names('pull[- ]?down'), 'pulldown'],
  [names('pull-?over|lat pull-in|lat pull-around|lat prayer'), 'pullover'],
  [names('row'), 'row'],
  [names('shrug'), 'shrug'],
  [names('lateral raise'), 'lateralRaise'],
  [names('front (shoulder )?raise|forward raise'), 'frontRaise'],
  [names('fl(ye?|ies)|cross-?over|pec deck'), 'fly'],
  [names('dip'), 'dip'],
  [
    names(
      '(push|press)[- ]?down|triceps? extension|french press|kickback|skull ?crusher|lying extension|overhead extension',
    ),
    'tricepsExtension',
  ],
  // Not every curl bends the elbow: a neck curl, a curl-up.
  [names('(?<!(neck|lower back) )curl(?![- ]up)'), 'curl'],
  [
    names(
      'shoulder press|overhead press|military press|arnold press|push press|seated press|(handstand|pike) push[- ]?up',
    ),
    'overheadPress',
  ],
  [names('bench press|chest press|floor press|push[- ]?up'), 'horizontalPress'],
  [
    names(
      "crunch|sit[- ]?up|curl[- ]up|v-up|leg raise|leg[- ]hip raise|knee raise|captain'?s chair|roll-?out|rollerout|twist|side bend|side bridge|plank|dead bug|dragon flag|hollow (body|hold)|l-sit|pallof press|wood ?chop(per)?",
    ),
    'core',
  ],
];

const PRESS = words('press(es)?');
const EXTENSION = words('extensions?');
const RAISE = words('raises?');

/** Where the name only says "press", the muscle tells which one is meant. */
const PRESS_OF: Readonly<Record<string, string>> = {
  shoulders: 'overheadPress',
  chest: 'horizontalPress',
  legs: 'squat',
};

/** Two exercises of one family train the same thing the same way; `other` is no family. */
export function movementOf({ name, primary_muscles: muscles }: RankedExercise): string {
  const lower = name.toLowerCase();
  const named = BY_NAME.find(([pattern]) => pattern.test(lower));
  if (named !== undefined) return named[1];
  const region = muscles[0] === undefined ? 'other' : muscleRegionOf(muscles[0]);
  const isTriceps = muscles.some((muscle) => muscleKey(muscle) === 'triceps');
  if (PRESS.test(lower)) return isTriceps ? 'horizontalPress' : (PRESS_OF[region] ?? 'other');
  if (EXTENSION.test(lower) && isTriceps) return 'tricepsExtension';
  return RAISE.test(lower) && region === 'shoulders' ? 'lateralRaise' : 'other';
}

/** Movements over several joints: they carry a workout and are done first. */
const COMPOUND: ReadonlySet<string> = new Set([
  ...['squat', 'lunge', 'hinge', 'bridge', 'power'],
  ...['horizontalPress', 'overheadPress', 'dip'],
  ...['pullUp', 'pulldown', 'row', 'uprightRow'],
]);
export const isCompoundFamily = (family: string): boolean => COMPOUND.has(family);

const NOT_TRAINING = words('stretch|pose|yoga|circles|foam|walk|run|jump rope|burpee|boxing');

/** Work a plan can ask sets and repetitions of: no stretch, no cardio, nothing held for time. */
export function isStrengthExercise(exercise: RankedExercise): boolean {
  const { input_mode: mode, equipment, primary_muscles: muscles, name } = exercise;
  if (mode === 'time' || mode === 'distance') return false;
  if (equipment.includes('cardio-machine') || equipment.includes('foam-roller')) return false;
  if (muscles.some((muscle) => muscleRegionOf(muscle) === 'cardio')) return false;
  return !NOT_TRAINING.test(name.toLowerCase());
}

const CLASSES: Readonly<Record<string, readonly string[]>> = {
  freeWeight: ['barbell', 'dumbbell', 'kettlebell', 'ez-bar', 'trap-bar'],
  machine: ['cable', 'machine', 'smith-machine', 'sled-machine'],
  bodyweight: ['bodyweight', 'pull-up-bar', 'dip-station', 'added-weight'],
};

/** How an exercise is loaded, by the equipment it is known by; null when it does not say. */
export function equipmentClassOf({ equipment: [first] }: RankedExercise): string | null {
  if (first === undefined) return null;
  return Object.entries(CLASSES).find(([, ids]) => ids.includes(first))?.[0] ?? 'other';
}
