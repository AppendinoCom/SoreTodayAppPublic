import type { CardioActivity } from './log.js';
import {
  isOutdoors,
  isOuting,
  isRunning,
  MODALITIES,
  MODALITY_IDS,
  modalityOf,
  type ModalityId,
} from './modality.js';
import { favouriteOf, type CardioPrefs, type CardioShape } from './prefs.js';
import type { SessionType } from './template.js';

/** Which activity a planned session is done on (the app's `modality_choice.dart`). */

export interface ChoiceContext {
  now: Date;
  /** What the lifter can train on where they are. */
  available: ReadonlySet<ModalityId>;
  prefs: CardioPrefs;
  history: readonly CardioActivity[];
  /** The legs are tired, or something that matters needs them soon: the gentlest on them. */
  sparesLegs?: boolean;
  /** Yesterday's activity: of equals another one. */
  avoid?: ModalityId | null;
}

const SUGGESTED = MODALITY_IDS.filter((id) => id !== 'other');
const without = (...left: ModalityId[]) => SUGGESTED.filter((id) => !left.includes(id));

/** The activities that suit a session, best first. */
const SUITED: Readonly<Record<SessionType, readonly ModalityId[]>> = {
  recoveryWalk: ['walk', 'treadmill', 'elliptical', 'bike', 'rowing', 'swim', 'cycle'],
  hiit: [
    'air-bike',
    'rowing',
    'bike',
    'ski-erg',
    'elliptical',
    'jump-rope',
    'stairs',
    'treadmill',
    'run',
  ],
  hills: ['treadmill', 'run', 'stairs', 'bike', 'air-bike', 'elliptical', 'cycle'],
  runWalk: ['run', 'treadmill'],
  long: without('jump-rope', 'air-bike'),
  easy: without('walk'),
  tempo: without('walk', 'hike'),
  intervals: without('walk', 'hike'),
};
export const suitedTo = (type: SessionType): readonly ModalityId[] => SUITED[type];

/**
 * The activities a place with the catalogue `items` allows; without a place nothing is ruled out.
 * What is done outside, and a swim, is always there; another activity is never planned.
 */
export const availableModalities = (items: readonly string[] | null): Set<ModalityId> =>
  new Set(
    MODALITIES.filter(
      ({ id, equipment }) =>
        id !== 'other' &&
        (items === null ||
          isOutdoors(id) ||
          isOuting(id) ||
          equipment.some((item) => items.includes(item))),
    ).map(({ id }) => id),
  );

const does = (prefs: CardioPrefs, id: ModalityId): boolean => !prefs.skipped.includes(id);
const isMachine = (id: ModalityId): boolean => !isOutdoors(id) && !isOuting(id);

/** The preferred activity of `shape` when the lifter does it and it is there; null is any. */
export function preferredAmong(
  prefs: CardioPrefs,
  shape: CardioShape,
  available: ReadonlySet<ModalityId>,
): ModalityId | null {
  const wanted = shape.activity;
  return wanted !== null && does(prefs, wanted) && available.has(wanted) ? wanted : null;
}

/** Of equals the first one. */
function leastBy<T>(items: readonly T[], score: (item: T) => number): T | undefined {
  let best: T | undefined;
  for (const item of items) if (best === undefined || score(item) < score(best)) best = item;
  return best;
}

const LOOK_BACK_MS = 14 * 86_400_000;

/** The one least used in the last two weeks; of equals the better suited. */
function leastUsed(
  suited: readonly ModalityId[],
  { history, now, avoid }: ChoiceContext,
): ModalityId {
  const since = now.getTime() - LOOK_BACK_MS;
  const used = (id: ModalityId) =>
    history.filter((a) => a.modality === id && Date.parse(a.at) >= since).length;
  return leastBy(
    suited,
    (id) => used(id) * 10 + (id === avoid ? 5 : 0) + suited.indexOf(id),
  ) as ModalityId;
}

/** A run outside, unless the lifter does not run: then the first thing they do on their own. */
const anyDone = (prefs: CardioPrefs): ModalityId =>
  (['run', 'walk', ...SUGGESTED.filter((id) => !isOuting(id))] as ModalityId[]).find((id) =>
    does(prefs, id),
  ) ?? 'run';

/**
 * The activity for a session: the gentlest on tired legs, running for a running focus, else the lifter's favourite when it
 * suits, else the one least used of late. An outing (a swim, a ride, a hike) only when it is the
 * favourite; what the lifter does not do never.
 */
export function chooseModality(type: SessionType, context: ChoiceContext): ModalityId {
  const { prefs } = context;
  const favourite = favouriteOf(prefs);
  const available = MODALITY_IDS.filter((id) => context.available.has(id) && does(prefs, id));
  const suited = suitedTo(type).filter(
    (id) => available.includes(id) && (!isOuting(id) || id === favourite),
  );
  const first = suited[0];
  if (first === undefined) {
    if (type === 'recoveryWalk' && available.includes('walk')) return 'walk';
    return available.find((id) => !isOuting(id)) ?? anyDone(prefs);
  }
  if (context.sparesLegs === true) return leastBy(suited, (id) => modalityOf(id).legLoad) ?? first;
  if (prefs.focus !== 'keepFit' || type === 'runWalk') {
    const running = suited.find(isRunning);
    if (running !== undefined) return running;
  }
  if (favourite !== null && suited.includes(favourite)) return favourite;
  return type === 'recoveryWalk' ? first : leastUsed(suited, context);
}

/**
 * What a block after lifting is done on: the preferred activity when it is there, else the machine
 * that spares the legs most, else anything suited to easy work.
 */
export function afterLiftingModality(
  prefs: CardioPrefs,
  available: ReadonlySet<ModalityId>,
): ModalityId {
  const usable = new Set(MODALITY_IDS.filter((id) => available.has(id) && does(prefs, id)));
  const preferred = preferredAmong(prefs, prefs.afterLifting, usable);
  if (preferred !== null) return preferred;
  const machines = [...usable].filter(isMachine);
  const suited = suitedTo('easy');
  return (
    leastBy(
      suited.filter((id) => machines.includes(id)),
      (id) => modalityOf(id).legLoad,
    ) ??
    suited.find((id) => usable.has(id)) ??
    machines[0] ??
    'walk'
  );
}

/**
 * The machine a session chosen outside moves to on a day with lifting, as the lifter is at the gym
 * anyway; null when `chosen` is a machine, is the lifter's favourite, or no machine suits.
 */
export function gymMachineFor(
  type: SessionType,
  context: ChoiceContext,
  chosen: ModalityId,
): ModalityId | null {
  if (isMachine(chosen) || favouriteOf(context.prefs) === chosen) return null;
  const suited = suitedTo(type).filter((id) => context.available.has(id) && isMachine(id));
  const first = suited[0];
  if (first === undefined) return null;
  const choice = chooseModality(type, { ...context, available: new Set(suited) });
  return suited.includes(choice) ? choice : first;
}
