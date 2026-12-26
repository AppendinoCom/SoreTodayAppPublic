/**
 * Pairing an exercise of the lifter with one of the library, as the app does it
 * (`app/lib/domain/library/library_link.dart`).
 */

/** The `library_id` of an exercise its lifter said is not the library's: never paired by name. */
export const UNPAIRED = '-';

/** What the pairing reads and fills; the rest of an exercise stays as it is. */
export interface PairedFields {
  library_id: string | null;
  primary_muscles: string[];
  secondary_muscles: string[];
  equipment: string[];
  instructions: string[];
}

export const isPaired = ({ library_id: id }: Pick<PairedFields, 'library_id'>): boolean =>
  id !== null && id !== UNPAIRED;

const orOf = (own: string[], twin: string[]): string[] => (own.length === 0 ? twin : own);

/** The exercise paired with `twin`: it takes the muscles, equipment and steps it lacks from there. */
export function pairedWith<E extends PairedFields>(exercise: E, twin: PairedFields): E {
  const primary = orOf(exercise.primary_muscles, twin.primary_muscles);
  return {
    ...exercise,
    library_id: twin.library_id,
    primary_muscles: primary,
    secondary_muscles: orOf(
      exercise.secondary_muscles,
      twin.secondary_muscles.filter((muscle) => !primary.includes(muscle)),
    ),
    equipment: orOf(exercise.equipment, twin.equipment),
    instructions: orOf(exercise.instructions, twin.instructions),
  };
}

/** The exercise no longer paired: the steps it had from its twin go, all else stays. */
export function unpairedFrom<E extends PairedFields>(exercise: E, twin: PairedFields | null): E {
  const steps = twin?.instructions ?? [];
  const isFromTwin =
    steps.length === exercise.instructions.length &&
    steps.every((step, index) => step === exercise.instructions[index]);
  return {
    ...exercise,
    library_id: UNPAIRED,
    instructions: isFromTwin ? [] : exercise.instructions,
  };
}
