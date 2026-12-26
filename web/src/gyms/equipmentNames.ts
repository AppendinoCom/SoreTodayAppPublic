import type { EquipmentCatalogue, GymNow } from '../api/types';
import { t } from '../text/text';

/**
 * What the server names in English (`api/src/engine/gyms/`), in the language of the page, by id. A
 * name not known here is shown as the server gives it.
 */

type Names = Readonly<Record<string, string>>;

const ITEMS: Names = {
  dumbbell: t('Dumbbells'),
  'adjustable-dumbbells': t('Adjustable dumbbells'),
  'dumbbell-handles': t('Loadable dumbbell handles'),
  barbell: t('Barbell'),
  'ez-bar': t('EZ curl bar'),
  'trap-bar': t('Trap bar'),
  'safety-squat-bar': t('Safety squat bar'),
  'fixed-barbells': t('Fixed-weight barbells'),
  'weight-plates': t('Weight plates'),
  kettlebell: t('Kettlebells'),
  'medicine-ball': t('Medicine ball'),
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
  'smith-machine': t('Smith machine'),
  'pull-up-bar': t('Pull-up bar'),
  'dip-station': t('Dip station'),
  'captains-chair': t("Captain's chair"),
  'roman-chair': t('Hyperextension bench'),
  'glute-ham-developer': t('Glute-ham developer'),
  landmine: t('Landmine'),
  'plyo-box': t('Plyo box'),
  'step-platform': t('Step platform'),
  'dual-cable': t('Dual adjustable pulley'),
  'cable-crossover': t('Cable crossover'),
  'single-cable': t('Single cable column'),
  'lat-pulldown': t('Lat pulldown'),
  'seated-cable-row': t('Seated cable row'),
  'rope-attachment': t('Rope attachment'),
  'straight-bar-attachment': t('Straight bar attachment'),
  'v-bar-attachment': t('V-bar attachment'),
  'lat-bar-attachment': t('Lat bar attachment'),
  'd-handles': t('D-handles'),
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
  'pec-deck': t('Pec deck / rear delt fly'),
  'shoulder-press': t('Shoulder press'),
  'lateral-raise-machine': t('Lateral raise machine'),
  'row-machine': t('Chest-supported row machine'),
  't-bar-row': t('T-bar row'),
  'pulldown-machine': t('Plate-loaded pulldown'),
  'pullover-machine': t('Pullover machine'),
  'assisted-pull-up': t('Assisted pull-up / dip'),
  'bicep-curl-machine': t('Bicep curl machine'),
  'triceps-machine': t('Triceps / dip machine'),
  'back-extension-machine': t('Back extension machine'),
  'reverse-hyper': t('Reverse hyper'),
  'ab-crunch-machine': t('Ab crunch machine'),
  'rotary-torso': t('Rotary torso'),
  'resistance-bands': t('Resistance bands'),
  'loop-bands': t('Loop bands'),
  'pull-up-bands': t('Pull-up assist bands'),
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
  pool: t('Swimming pool'),
  'ab-wheel': t('Ab wheel'),
  'stability-ball': t('Stability ball'),
  bosu: t('BOSU ball'),
  'foam-roller': t('Foam roller'),
  'exercise-mat': t('Exercise mat'),
  sled: t('Push sled'),
  'battle-ropes': t('Battle ropes'),
  'climbing-rope': t('Climbing rope'),
  'stretching-strap': t('Stretching strap'),
  parallettes: t('Parallettes'),
  'hand-gripper': t('Hand gripper'),
  'wrist-roller': t('Wrist roller'),
  tire: t('Tire'),
  sledgehammer: t('Sledgehammer'),
};

const CATEGORIES: Names = {
  freeWeights: t('Free weights'),
  benchesRacks: t('Benches and racks'),
  cable: t('Cables'),
  machines: t('Machines'),
  bandsSuspension: t('Bands and suspension'),
  cardio: t('Cardio'),
  accessories: t('Accessories'),
};

const PRESETS: Readonly<Record<string, { name: string; hint: string }>> = {
  commercial: { name: t('Large gym'), hint: t('Everything') },
  home: { name: t('Home gym'), hint: t('Dumbbells and a bench') },
  hotel: { name: t('Hotel'), hint: t('Light dumbbells and cardio') },
  bodyweight: { name: t('Bodyweight'), hint: t('No equipment') },
  outdoors: { name: t('Outdoors'), hint: t('Bars in a park') },
};

/** The ready-made gyms for a day away. */
const TRAVEL: Names = {
  hotel: t('Hotel gym'),
  bodyweight: t('No equipment'),
  outdoors: t('Park or outdoors'),
};

/** The gym trained at now by its name; null without one. */
export const gymNameOf = ({ gym, travel }: GymNow): string | null =>
  gym === null ? null : ((travel === null ? undefined : TRAVEL[travel]) ?? gym.name);

/** The catalogue as it is shown; a search still finds every item by its English name. */
export const shownCatalogue = (catalogue: EquipmentCatalogue): EquipmentCatalogue => ({
  ...catalogue,
  categories: catalogue.categories.map((category) => ({
    ...category,
    name: CATEGORIES[category.id] ?? category.name,
    items: category.items.map((item) => ({
      ...item,
      name: ITEMS[item.id] ?? item.name,
      words: [...item.words, item.name],
    })),
  })),
  presets: catalogue.presets.map((preset) => ({ ...preset, ...PRESETS[preset.id] })),
  travel: catalogue.travel.map(({ id, name }) => ({ id, name: TRAVEL[id] ?? name })),
});
