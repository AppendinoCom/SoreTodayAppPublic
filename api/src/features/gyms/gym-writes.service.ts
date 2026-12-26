import {
  deletedRow,
  instantNow,
  liveRow,
  writeMoment,
  writeThrough,
  type RowWriter,
} from '../../db/row-writer.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import { equipmentToStore, TRAVEL_NAMES } from '../../engine/gyms/equipment-catalogue.js';
import type { IncomingRow } from '../../engine/sync/rows.js';
import type { DecodedRow } from '../../model/decode.js';
import type { GymWeights } from '../../model/gym-weights.js';
import { ROW_DATA } from '../../model/rows.js';
import { createGymNow, GYM_SETTINGS, lifterDay, type GymNow } from './active-gym.js';
import type { GymsRepository } from './gyms.repository.js';
import { gymView, type GymView } from './gyms.service.js';

export interface GymInput {
  id?: string | undefined;
  name: string;
  equipment: string[];
  note?: string | null | undefined;
  weights?: GymWeights | null | undefined;
}

export type GymChange = { [K in keyof Omit<GymInput, 'id'>]?: GymInput[K] | undefined };

/** Where the lifter says they train: a gym of theirs or none, or a ready-made one for a day away. */
export type GymChoice = { gym_id: string | null; only_today: boolean } | { travel: string };

export interface GymWritesService {
  /** A new gym after the others; the first one becomes the usual gym. Null when the id is taken. */
  create(userId: string, input: GymInput): Promise<GymView | null>;
  change(userId: string, id: string, change: GymChange): Promise<GymView | null>;
  /** A copy of a gym with its equipment, weights and note, after the others. */
  duplicate(userId: string, id: string): Promise<GymView | null>;
  /** Deletes a gym; when it was the usual one, the first of the others takes its place. */
  remove(userId: string, id: string): Promise<boolean>;
  /** Null when the gym is not one of the lifter's. */
  choose(userId: string, choice: GymChoice): Promise<GymNow | null>;
}

export interface GymWritesDeps {
  scope: UserScope;
  writer: RowWriter;
  repository: GymsRepository;
  now: () => Date;
  newId: () => string;
}

type Gym = DecodedRow<'gyms'>;

const noteOf = (note: string | null | undefined): string | null => note?.trim() || null;

const nextPosition = (gyms: readonly Gym[]): number =>
  gyms.reduce((max, gym) => Math.max(max, gym.data.position + 1), 0);

/** Settings to write: a value, or null to forget the key as the app does. */
type SettingWrites = Partial<Record<(typeof GYM_SETTINGS)[keyof typeof GYM_SETTINGS], unknown>>;

/** The usual gym, with the choice made for one day only giving way to it. */
const usualGym = (id: string | null): SettingWrites => ({
  [GYM_SETTINGS.usual]: id,
  [GYM_SETTINGS.today]: null,
});

function createStore(deps: GymWritesDeps) {
  const { repository, now } = deps;
  const settingRows = async (
    trx: UserTransaction,
    writes: SettingWrites,
  ): Promise<IncomingRow[]> => {
    const keys = Object.keys(writes) as (keyof SettingWrites)[];
    const stored = await repository.settings(trx, keys);
    const at = writeMoment(now, ...[...stored.values()].map((row) => row.updatedAt));
    return keys.map((key) =>
      writes[key] === null
        ? deletedRow('settings', key, at)
        : liveRow('settings', key, at, ROW_DATA.settings.parse({ value: writes[key] })),
    );
  };
  return {
    settingRows,
    write: (trx: UserTransaction, userId: string, rows: readonly IncomingRow[]) =>
      writeThrough(deps.writer, trx, userId, rows),
    async gym(trx: UserTransaction, id: string): Promise<Gym | null> {
      return (await repository.list(trx)).find((gym) => gym.id === id) ?? null;
    },
  };
}

type Store = ReturnType<typeof createStore>;

/** Adds a gym behind the others, and makes the first one the gym the lifter trains at. */
async function addGym(
  deps: GymWritesDeps,
  store: Store,
  trx: UserTransaction,
  userId: string,
  input: GymInput,
): Promise<GymView | null> {
  const gyms = await deps.repository.list(trx);
  const id = input.id ?? `gym-${deps.newId()}`;
  if (gyms.some((gym) => gym.id === id)) return null;
  const data = ROW_DATA.gyms.parse({
    name: input.name,
    equipment: equipmentToStore(input.equipment),
    position: nextPosition(gyms),
    note: noteOf(input.note),
    weights: input.weights ?? null,
  });
  await store.write(trx, userId, [
    liveRow('gyms', id, instantNow(deps.now), data),
    ...(gyms.length === 0 ? await store.settingRows(trx, usualGym(id)) : []),
  ]);
  return stored(store, trx, id);
}

async function stored(store: Store, trx: UserTransaction, id: string): Promise<GymView> {
  const gym = await store.gym(trx, id);
  if (gym === null) throw new Error('A gym was not stored');
  return gymView(gym);
}

async function changeGym(
  deps: GymWritesDeps,
  store: Store,
  trx: UserTransaction,
  userId: string,
  gym: Gym,
  change: GymChange,
): Promise<GymView> {
  const { data } = gym;
  const next = ROW_DATA.gyms.parse({
    ...data,
    name: change.name ?? data.name,
    equipment: change.equipment === undefined ? data.equipment : equipmentToStore(change.equipment),
    note: change.note === undefined ? data.note : noteOf(change.note),
    weights: change.weights === undefined ? data.weights : change.weights,
  });
  const at = writeMoment(deps.now, gym.updatedAt);
  await store.write(trx, userId, [liveRow('gyms', gym.id, at, next)]);
  return stored(store, trx, gym.id);
}

async function removeGym(
  deps: GymWritesDeps,
  store: Store,
  trx: UserTransaction,
  userId: string,
  gym: Gym,
): Promise<void> {
  const left = (await deps.repository.list(trx)).filter(({ id }) => id !== gym.id);
  const settings = await deps.repository.settings(trx, [GYM_SETTINGS.usual]);
  const wasUsual = settings.get(GYM_SETTINGS.usual)?.data.value === gym.id;
  await store.write(trx, userId, [
    deletedRow('gyms', gym.id, writeMoment(deps.now, gym.updatedAt)),
    ...(wasUsual ? await store.settingRows(trx, usualGym(left[0]?.id ?? null)) : []),
  ]);
}

/** What a choice writes; null when it names a gym the lifter does not have. */
async function choiceWrites(
  deps: GymWritesDeps,
  store: Store,
  trx: UserTransaction,
  choice: GymChoice,
): Promise<SettingWrites | null> {
  const day = await lifterDay(trx, deps.now);
  if ('travel' in choice) {
    const { travel } = choice;
    return { [GYM_SETTINGS.today]: { day, travel, name: TRAVEL_NAMES[travel] ?? travel } };
  }
  const { gym_id: id, only_today: onlyToday } = choice;
  if (id !== null && (await store.gym(trx, id)) === null) return null;
  if (!onlyToday) return usualGym(id);
  const settings = await deps.repository.settings(trx, [GYM_SETTINGS.usual]);
  // The usual gym for today is no choice for today: it goes back to it.
  const isUsual = id === null || settings.get(GYM_SETTINGS.usual)?.data.value === id;
  return { [GYM_SETTINGS.today]: isUsual ? null : { day, gym: id } };
}

export function createGymWritesService(deps: GymWritesDeps): GymWritesService {
  const { scope } = deps;
  const store = createStore(deps);
  const gymNow = createGymNow(deps.repository, deps.now);
  const onGym = <T>(
    userId: string,
    id: string,
    act: (trx: UserTransaction, gym: Gym) => Promise<T>,
  ): Promise<T | null> =>
    scope(userId, async (trx) => {
      const gym = await store.gym(trx, id);
      return gym === null ? null : act(trx, gym);
    });
  return {
    create: (userId, input) => scope(userId, (trx) => addGym(deps, store, trx, userId, input)),
    change: (userId, id, change) =>
      onGym(userId, id, (trx, gym) => changeGym(deps, store, trx, userId, gym, change)),
    duplicate: (userId, id) =>
      onGym(userId, id, (trx, { data }) =>
        addGym(deps, store, trx, userId, { ...data, name: `${data.name} (copy)` }),
      ),
    remove: async (userId, id) =>
      (await onGym(userId, id, async (trx, gym) => {
        await removeGym(deps, store, trx, userId, gym);
        return true;
      })) ?? false,
    choose: (userId, choice) =>
      scope(userId, async (trx) => {
        const writes = await choiceWrites(deps, store, trx, choice);
        if (writes === null) return null;
        await store.write(trx, userId, await store.settingRows(trx, writes));
        return gymNow(trx);
      }),
  };
}
