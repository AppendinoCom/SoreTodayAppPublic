import {
  isRunning,
  knownModality,
  MODALITIES,
  modalityOf,
  type ActivityType,
  type ModalityId,
} from './modality.js';
import type { SessionType } from './template.js';

/** Cardio of the weekly plan: what the lifter's planned activity starts as (`activityCardio`). */

export type PlannedEffort = 'easy' | 'moderate' | 'hard';

/** An activity as the plan stores it, as far as its cardio goes. */
export interface PlannedActivity {
  type: string;
  modality?: unknown;
  distanceKm?: number | null | undefined;
  effort?: string | undefined;
}

export interface PlannedCardio {
  type: SessionType;
  modality: ModalityId;
}

/** From this many minutes an easy or moderate activity is the long one. */
const LONG_MINUTES = 60;

const OWN_MODALITY: Partial<Record<string, ModalityId>> = {
  run: 'run',
  ride: 'cycle',
  swim: 'swim',
  hike: 'hike',
  sport: 'other',
};

/** The modality an activity type stands for by itself; null for lifting, a hard day and rest. */
export const modalityOfType = (type: string): ModalityId | null => OWN_MODALITY[type] ?? null;

/** What an activity is done on: its own modality when more exact than its type, else the type's. */
export function modalityOfActivity(activity: PlannedActivity): ModalityId | null {
  const own = modalityOfType(activity.type);
  if (own === null) return null;
  const exact = knownModality(activity.modality)?.id ?? 'other';
  return exact === 'other' ? own : exact;
}

/**
 * The minutes a planned activity counts for: its time; for a run at least what its distance takes
 * at an easy pace; without a time that of its distance, else the usual length.
 */
export function plannedMinutes(
  modality: ModalityId,
  minutes: number | null,
  km: number | null,
): number {
  const { easyMinutesPerKm, usualMinutes } = modalityOf(modality);
  const byDistance = km === null || easyMinutesPerKm === null ? null : km * easyMinutesPerKm;
  if (minutes === null) return byDistance ?? usualMinutes;
  return isRunning(modality) && byDistance !== null ? Math.max(minutes, byDistance) : minutes;
}

/**
 * The cardio session an activity starts as: tempo when hard, long from an hour, else easy. Null
 * for lifting, a rest day or a hard day of anything.
 */
export function activityCardio(
  activity: PlannedActivity,
  minutes: number | null,
): PlannedCardio | null {
  const modality = modalityOfActivity(activity);
  if (modality === null) return null;
  const km = activity.distanceKm ?? null;
  const isKnown = minutes !== null || km !== null;
  const isLong = isKnown && plannedMinutes(modality, minutes, km) >= LONG_MINUTES;
  if (activity.effort === 'hard') return { modality, type: 'tempo' };
  return { modality, type: isLong ? 'long' : 'easy' };
}

/** The type and modality a way of doing cardio is planned as; no modality where the type says it. */
export function plannedAs(modality: ModalityId): { type: ActivityType; modality?: ModalityId } {
  const type = modalityOf(modality).activityType;
  return modalityOfType(type) === modality ? { type } : { type, modality };
}

/** Whether cardio done on `modalities` is the planned activity: any run is a run, any ride a ride. */
export function fulfils(type: string, modalities: ReadonlySet<ModalityId>): boolean {
  if (type === 'sport' || type === 'hardDay') return modalities.size > 0;
  return MODALITIES.some(
    ({ id, activityType }) => activityType === type && type !== 'sport' && modalities.has(id),
  );
}

/** Minutes a kilometre is counted at when a plan with a distance alone is started. */
const START_MINUTES_PER_KM: Partial<Record<string, number>> = {
  run: 6,
  ride: 2.5,
  swim: 20,
  hike: 12,
};

/** The length the phone starts a planned activity with: its time, else its distance's, else 30. */
export function startMinutes(activity: PlannedActivity, minutes: number | null): number {
  if (minutes !== null) return minutes;
  const perKm = START_MINUTES_PER_KM[activity.type];
  const km = activity.distanceKm;
  return perKm === undefined || typeof km !== 'number' ? 30 : Math.round(km * perKm);
}
