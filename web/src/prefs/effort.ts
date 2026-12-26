import type { AppPrefsWeb, EffortScale } from './appPrefs';

/** How effort shows somewhere: on the lifter's scale, or not at all (null). */
export type EffortShown = EffortScale | null;

/** RPE tops out at 10, a set to failure: RIR 0. */
const RPE_MAX = 10;
const tidy = (value: number): number => Math.round(value * 100) / 100;

/** A stored RIR on the scale. Effort is always stored as RIR; RPE is `10 - RIR`. */
export const showEffort = (rir: number, scale: EffortScale): number =>
  scale === 'rir' ? rir : tidy(RPE_MAX - rir);

/** What was typed on the scale, as RIR to store; neither scale goes under RIR 0. */
export function storeEffort(typed: number, scale: EffortScale): number {
  const rir = scale === 'rir' ? typed : RPE_MAX - typed;
  return rir < 0 ? 0 : tidy(rir);
}

export const effortName = (scale: EffortScale): string => (scale === 'rir' ? 'RIR' : 'RPE');

/** `RIR 2`, or `RPE 8` for the same set. */
export const effortText = (rir: number, scale: EffortScale): string =>
  `${effortName(scale)} ${showEffort(rir, scale)}`;

/** Whether effort is tracked: as the program or routine chose (`on`, `off`), else by the setting. */
export const tracksEffort = (setting: boolean, own: unknown): boolean =>
  own === 'on' || (own !== 'off' && setting);

/** How effort shows on the pages of a program, routine or workout that chose `own`. */
export const effortOf = (prefs: AppPrefsWeb, own?: unknown): EffortShown =>
  tracksEffort(prefs.trackEffort, own) ? prefs.effortScale : null;

/** Whether a plan asks for effort: it aims for a RIR on a set that is not a warm-up. */
export const asksForEffort = (
  sets: readonly { type?: string | undefined; rir?: number | null | undefined }[],
): boolean => sets.some((set) => set.type !== 'warmup' && set.rir != null);
