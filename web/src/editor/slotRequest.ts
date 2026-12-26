import type { CardioRequest } from '../cardio/types';
import type { Loose, SlotDocument } from './model';
import { slotSets } from './sets';

/** The sets of a slot, the part of it a session is read from. */
export function setsOf({ warmups, sets, extensions }: SlotDocument): Loose {
  return { ...(warmups && { warmups }), ...(sets && { sets }), ...(extensions && { extensions }) };
}

/**
 * What the builder starts from: the sets of the slot, or nothing when they say neither how long nor
 * how hard, as those of an exercise just added. The row reads "No target yet" then, so the builder
 * shows no block of its own making.
 */
export function requestOf(slot: SlotDocument): CardioRequest {
  const { warmups, working, intensity } = slotSets(slot);
  const blank = [...warmups, ...working, ...intensity].every(
    ({ seconds, meters, cardio }) => !seconds && !meters && !cardio,
  );
  return blank ? { blocks: [] } : { slot: setsOf(slot) };
}
