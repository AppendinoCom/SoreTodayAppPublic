import { programDays, type JsonRecord } from './program-day.js';

/** What becomes of planned percentages when the exercise of a slot changes. */

const slotsOf = (value: unknown): readonly JsonRecord[] =>
  Array.isArray(value) ? (value as readonly JsonRecord[]) : [];

/**
 * The new slots of a routine or a day. Where a slot got another exercise, whose maximum its
 * percentages count from described the old one and goes, as in the app (`withExercise`); a client
 * that means another lift names it anew. The percentages themselves stay, and count from the
 * maximum of the new exercise.
 */
export function withFreshPercentOf<S extends JsonRecord>(
  before: readonly JsonRecord[],
  after: readonly S[],
): S[] {
  const saved = new Map(before.map((slot) => [slot['id'], slot]));
  return after.map((slot) => {
    const old = saved.get(slot['id']);
    const isStale =
      old !== undefined &&
      old['exercise'] !== slot['exercise'] &&
      slot['percentOf'] !== undefined &&
      slot['percentOf'] === old['percentOf'];
    if (!isStale) return slot;
    const fresh = { ...slot };
    delete fresh['percentOf'];
    return fresh;
  });
}

/** {@link withFreshPercentOf} for every day of an edited program. */
export function programWithFreshPercentOf<P extends JsonRecord>(saved: JsonRecord, edited: P): P {
  const slots = programDays(saved).flatMap((day) => slotsOf(day['slots']));
  const days = programDays(edited).map((day) =>
    day['slots'] === undefined
      ? day
      : { ...day, slots: withFreshPercentOf(slots, slotsOf(day['slots'])) },
  );
  return { ...edited, days };
}
