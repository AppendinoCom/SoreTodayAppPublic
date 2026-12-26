import { readable } from './ownExercise';
import { t, tc } from '../text/text';

/**
 * Muscles and equipment as they are shown. The names in the data (`Mid Back`, `pull-up-bar`) are
 * identities: they are compared and sent as they are, and only written through these functions.
 */

/** The muscles of the vocabulary and those programs name beside it. */
const MUSCLES: Readonly<Record<string, string>> = {
  chest: t('Chest'),
  back: tc('body', 'Back'),
  lats: t('Lats'),
  'mid back': t('Mid back'),
  'lower back': t('Lower back'),
  'upper back': t('Upper back'),
  traps: t('Traps'),
  neck: t('Neck'),
  shoulders: t('Shoulders'),
  'front delts': t('Front delts'),
  'side delts': t('Side delts'),
  'rear delts': t('Rear delts'),
  biceps: t('Biceps'),
  triceps: t('Triceps'),
  forearms: t('Forearms'),
  abs: t('Abs'),
  obliques: t('Obliques'),
  serratus: t('Serratus'),
  legs: t('Legs'),
  quads: t('Quads'),
  hamstrings: t('Hamstrings'),
  glutes: t('Glutes'),
  adductors: t('Adductors'),
  abductors: t('Abductors'),
  'hip flexors': t('Hip flexors'),
  calves: t('Calves'),
  cardio: t('Cardio'),
  'full body': t('Full body'),
  'weak point': t('Weak point'),
};

const REGIONS: Readonly<Record<string, string>> = {
  arms: t('Arms'),
  core: t('Core'),
  other: t('Other'),
};

const EQUIPMENT: Readonly<Record<string, string>> = {
  // What an exercise needs (the app's `Equipment`).
  bodyweight: t('Bodyweight'),
  barbell: t('Barbell'),
  dumbbell: t('Dumbbell'),
  kettlebell: t('Kettlebell'),
  'ez-bar': t('Ez bar'),
  'trap-bar': t('Trap bar'),
  cable: t('Cable'),
  machine: t('Machine'),
  'smith-machine': t('Smith machine'),
  'sled-machine': t('Sled machine'),
  band: t('Band'),
  'pull-up-bar': t('Pull up bar'),
  'dip-station': t('Dip station'),
  bench: t('Bench'),
  'added-weight': t('Added weight'),
  'stability-ball': t('Stability ball'),
  'medicine-ball': t('Medicine ball'),
  bosu: t('Bosu'),
  'foam-roller': t('Foam roller'),
  'ab-wheel': t('Ab wheel'),
  rope: t('Rope'),
  'cardio-machine': t('Cardio machine'),
  other: t('Other'),
  // What only a gym lists (fixtures/equipment-catalogue.json).
  'adjustable-dumbbells': t('Adjustable dumbbells'),
  'dumbbell-handles': t('Dumbbell handles'),
  'safety-squat-bar': t('Safety squat bar'),
  'fixed-barbells': t('Fixed barbells'),
  'weight-plates': t('Weight plates'),
  'slam-ball': t('Slam ball'),
  sandbag: t('Sandbag'),
  'weight-vest': t('Weight vest'),
  'dip-belt': t('Dip belt'),
  'ankle-weights': t('Ankle weights'),
  'flat-bench': t('Flat bench'),
  'adjustable-bench': t('Adjustable bench'),
  'incline-bench': t('Incline bench'),
  'decline-bench': t('Decline bench'),
  'bench-press-station': t('Bench press station'),
  'preacher-bench': t('Preacher bench'),
  'squat-rack': t('Squat rack'),
  'power-rack': t('Power rack'),
  'captains-chair': t('Captains chair'),
  'roman-chair': t('Roman chair'),
  'glute-ham-developer': t('Glute ham developer'),
  landmine: t('Landmine'),
  'plyo-box': t('Plyo box'),
  'step-platform': t('Step platform'),
  'dual-cable': t('Dual cable'),
  'cable-crossover': t('Cable crossover'),
  'single-cable': t('Single cable'),
  'lat-pulldown': t('Lat pulldown'),
  'seated-cable-row': t('Seated cable row'),
  'rope-attachment': t('Rope attachment'),
  'straight-bar-attachment': t('Straight bar attachment'),
  'v-bar-attachment': t('V bar attachment'),
  'lat-bar-attachment': t('Lat bar attachment'),
  'd-handles': t('D handles'),
  'ankle-strap': t('Ankle strap'),
  'leg-press': t('Leg press'),
  'hack-squat': t('Hack squat'),
  'pendulum-squat': t('Pendulum squat'),
  'belt-squat': t('Belt squat'),
  'leg-extension': t('Leg extension'),
  'seated-leg-curl': t('Seated leg curl'),
  'lying-leg-curl': t('Lying leg curl'),
  'standing-leg-curl': t('Standing leg curl'),
  'hip-abductor': t('Hip abductor'),
  'hip-adductor': t('Hip adductor'),
  'hip-thrust-machine': t('Hip thrust machine'),
  'glute-kickback-machine': t('Glute kickback machine'),
  'standing-calf-raise': t('Standing calf raise'),
  'seated-calf-raise': t('Seated calf raise'),
  'chest-press': t('Chest press'),
  'incline-chest-press': t('Incline chest press'),
  'pec-deck': t('Pec deck'),
  'shoulder-press': t('Shoulder press'),
  'lateral-raise-machine': t('Lateral raise machine'),
  'row-machine': t('Row machine'),
  't-bar-row': t('T bar row'),
  'pulldown-machine': t('Pulldown machine'),
  'pullover-machine': t('Pullover machine'),
  'assisted-pull-up': t('Assisted pull up'),
  'bicep-curl-machine': t('Bicep curl machine'),
  'triceps-machine': t('Triceps machine'),
  'back-extension-machine': t('Back extension machine'),
  'reverse-hyper': t('Reverse hyper'),
  'ab-crunch-machine': t('Ab crunch machine'),
  'rotary-torso': t('Rotary torso'),
  'resistance-bands': t('Resistance bands'),
  'loop-bands': t('Loop bands'),
  'pull-up-bands': t('Pull up bands'),
  'suspension-trainer': t('Suspension trainer'),
  'gymnastic-rings': t('Gymnastic rings'),
  treadmill: t('Treadmill'),
  'rowing-machine': t('Rowing machine'),
  'stationary-bike': t('Stationary bike'),
  'recumbent-bike': t('Recumbent bike'),
  'spin-bike': t('Spin bike'),
  'air-bike': t('Air bike'),
  elliptical: t('Elliptical'),
  'stair-climber': t('Stair climber'),
  'ski-erg': t('Ski erg'),
  'arm-ergometer': t('Arm ergometer'),
  'jump-rope': t('Jump rope'),
  pool: t('Pool'),
  'exercise-mat': t('Exercise mat'),
  sled: t('Sled'),
  'battle-ropes': t('Battle ropes'),
  'climbing-rope': t('Climbing rope'),
  'stretching-strap': t('Stretching strap'),
  parallettes: t('Parallettes'),
  'hand-gripper': t('Hand gripper'),
  'wrist-roller': t('Wrist roller'),
  tire: t('Tire'),
  sledgehammer: t('Sledgehammer'),
};

const known = (words: Readonly<Record<string, string>>, id: string) =>
  Object.hasOwn(words, id) ? words[id] : undefined;

/** "Side Delts" and `side-delts` as the web writes them: "Side delts". A name of its own stays. */
export function muscleWord(muscle: string): string {
  const id = muscle
    .trim()
    .toLowerCase()
    .replace(/[-_\s]+/g, ' ');
  return known(MUSCLES, id) ?? readable(muscle.toLowerCase());
}

/** A region of `MUSCLES_BY_REGION`; most are named as their general muscle. */
export const regionWord = (region: string): string =>
  known(REGIONS, region.toLowerCase()) ?? muscleWord(region);

/** `pull-up-bar` as "Pull up bar". An unknown piece is only made readable. */
export const equipmentWord = (id: string): string =>
  known(EQUIPMENT, id.toLowerCase()) ?? readable(id);
